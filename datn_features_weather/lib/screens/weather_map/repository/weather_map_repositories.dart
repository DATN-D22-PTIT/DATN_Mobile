import 'dart:async';

import 'package:datn_utilities/index.dart';

import '../model/map_config_model.dart';
import '../model/map_advisory_model.dart';
import '../model/map_place_model.dart';
import '../model/map_selection_model.dart';
import '../model/map_weather_model.dart';
import '../model/province_boundary_model.dart';
import '../service/weather_map_service.dart';
import 'map_simulation_mixin.dart';

class WeatherMapRepositories extends BaseRepository<WeatherMapService>
    with MapSimulationMixin {
  WeatherMapRepositories(super.service);

  // ---- MapSimulationMixin ----
  @override
  String get layerMetricField => layer.metricField;

  @override
  bool get isDisposed => _disposed;

  @override
  void onSimulationOverlayChanged() {
    colorVersion++;
    notifyListeners();
  }

  /// Tên tỉnh đang mô phỏng (backend chạy theo cả tỉnh).
  String? get simulationProvinceName {
    final String? code = simulation?.regionCode;
    if (code == null) return null;
    final ProvinceModel? p = boundaries?.byCode[code];
    return p?.fullName ?? p?.name ?? simulation!.placeName;
  }

  /// Vùng đang tô kết quả mô phỏng lần build trước: đổi (bắt đầu / dừng / chọn
  /// nơi khác) thì vẽ lại màu và lớp xã.
  String? _lastSimOverlay;

  bool advisoryTodayOnly = true;
  bool advisoryDangerOnly = false;
  Map<String, List<MapAdvisoryModel>> get advisoryGroups => advisories.groups(
      todayOnly: advisoryTodayOnly, dangerOnly: advisoryDangerOnly);

  /// GeoJSON kinh/vĩ độ, không phụ thuộc zoom hay vị trí pixel trên màn hình.
  Map<String, dynamic> buildAdvisoryGeoJson() => {
        'type': 'FeatureCollection',
        'features': [
          for (final items in advisoryGroups.values)
            if (items.first.rank >= 2 &&
                boundaries?.byCode[items.first.regionCode]?.centroidLat !=
                    null &&
                boundaries?.byCode[items.first.regionCode]?.centroidLon != null)
              {
                'type': 'Feature',
                'geometry': {
                  'type': 'Point',
                  'coordinates': [
                    boundaries!.byCode[items.first.regionCode]!.centroidLon!,
                    boundaries!.byCode[items.first.regionCode]!.centroidLat!,
                  ]
                },
                'properties': {
                  'code': items.first.regionCode,
                  'icon': 'advisory-${items.first.type}-${items.first.level}'
                },
              },
        ],
      };

  void setAdvisoryFilter({bool? todayOnly, bool? dangerOnly}) {
    advisoryTodayOnly = todayOnly ?? advisoryTodayOnly;
    advisoryDangerOnly = dangerOnly ?? advisoryDangerOnly;
    notifyListeners();
  }

  MapAdvisoriesModel advisories = const MapAdvisoriesModel();
  Status statusAdvisories = Status.none;

  Future<void> loadAdvisories() async {
    if (statusAdvisories == Status.loading || _disposed) return;
    startLoading(() => statusAdvisories = Status.loading);
    try {
      final result = await service.getAdvisories();
      if (_disposed) return;
      advisories = result;
      if (result.items.isEmpty) {
        receivedNoData(() => statusAdvisories = Status.noData);
      } else {
        finishLoading(() => statusAdvisories = Status.loaded);
      }
    } catch (_) {
      if (_disposed) return;
      receivedError(() => statusAdvisories = Status.error);
    }
  }

  static Duration refreshInterval = const Duration(minutes: 10);
  static const int searchMinLength = 2;

  static List<String> _extraLayerKeys = ['uv', 'pressure'];

  static const int maxCommuneProvinces = 6;

  static const double selectedProvinceCommuneZoom = 7;

  static List<String> _communeDetailLayerKeys = ['feelsLike', 'uv', 'pressure'];

  static List<String> _communeMetricLayerKeys = [
    'temp',
    'cloud',
    'wind',
    'rain',
    'humidity',
    'feelsLike',
    'uv',
    'pressure',
  ];

  Status statusMap = Status.none;
  MapConfigModel config = MapConfigModel.defaults;
  String layerKey = MapLayerCatalog.defaultKey;
  ProvinceBoundariesModel? boundaries;
  AllWeatherModel allWeather = AllWeatherModel.empty;
  Map<String, LayerValueModel> layerByCode = {};

  int choroplethVersion = 0;

  List<String> communeProvinces = [];

  int communeVersion = 0;

  MapSelectionModel? selection;
  List<SearchItemModel> suggestions = [];
  bool searching = false;
  bool searchCompleted = false;

  String? notice;

  static const int timelineHours = 12;
  static Duration playStep = const Duration(milliseconds: 700);

  static Duration playTick = mapPlayTick;
  List<DateTime> timeline = [];
  List<String> _timelineIso = [];
  int timeIndex = 0;
  bool playing = false;

  double phase = 0;

  int colorVersion = 0;
  Timer? _playTimer;

  int _holdMs = 0;

  final Stopwatch _clock = Stopwatch();
  int _lastMs = 0;
  final Map<String, Map<String, LayerValueModel>> _provinceAt = {};
  final Map<String, Future<void>> _provinceAtPending = {};

  final Map<String, CommuneBoundariesModel> _communeGeo = {};
  final Set<String> _communeGeoPending = {};
  final Map<String, DateTime> _communeGeoFailedAt = {};
  final Map<String, _LayerCache> _communeValues = {};
  final Map<String, Future<void>> _communeValuesPending = {};
  List<String> _wantedCommuneProvinces = [];
  double _zoom = 0;
  List<double>? _viewBbox;

  WeatherMetricsModel? _selectionPoint;

  final Map<String, Map<String, LayerValueModel>> _extraLayers = {};
  DateTime? _extraLoadedAt;
  Future<void>? _extraLoading;
  Timer? _refreshTimer;
  Timer? _communeBump;
  static const Duration communeBatchDelay = Duration(milliseconds: 200);
  int _selectionToken = 0;
  int _searchToken = 0;
  bool _disposed = false;

  List<MapLayerModel> get layers => config.layers;

  MapLayerModel get layer => layers.firstWhere(
        (l) => l.key == layerKey,
        orElse: () => layers.first,
      );

  bool get hasBasemap => config.basemap != null;

  bool get atNow => timeIndex == 0 || timeline.isEmpty;

  DateTime? get forecastAt => atNow ? null : timeline[timeIndex];

  String? get _timeIso => atNow ? null : _timelineIso[timeIndex];

  double get position => timeIndex + phase;

  String? _isoAt(int index) =>
      index <= 0 || index >= _timelineIso.length ? null : _timelineIso[index];

  Map<String, double>? get hourProvinceValues {
    final Map<String, double>? sim = simOverlayValues;
    if (sim != null) return sim;
    if (atNow && phase == 0) return null;
    return _blend((t) => _provinceValuesAt(layerKey, t));
  }

  Map<String, double>? get hourCommuneValues {
    if (simOverlayRegion != null) return const {};
    if (atNow && phase == 0) return null;
    return _blend((t) => _communeValuesAt(layerKey, t));
  }

  Map<String, double> _blend(Map<String, double> Function(String? time) at) {
    final Map<String, double> a = at(_isoAt(timeIndex));
    if (phase == 0) return a;
    final Map<String, double> b = at(_isoAt(timeIndex + 1));
    return {
      for (final MapEntry<String, double> e in a.entries)
        // Làm tròn 0.1: nhịp nào không đổi màu thì bản đồ bỏ qua.
        e.key: b[e.key] == null
            ? e.value
            : ((e.value + (b[e.key]! - e.value) * phase) * 10).roundToDouble() /
                10,
    };
  }

  Map<String, double> _provinceValuesAt(String layer, String? time) {
    final Map<String, LayerValueModel> src =
        time == null ? layerByCode : (_provinceAt['$layer@$time'] ?? {});
    final Map<String, double> out = {};
    if (time == null) {
      for (final String code in boundaries?.byCode.keys ?? <String>[]) {
        final double? v = valueOf(code);
        if (v != null) out[code] = v;
      }
      return out;
    }
    src.forEach((code, m) {
      if (m.value != null) out[code] = m.value!;
    });
    return out;
  }

  Map<String, double> _communeValuesAt(String layer, String? time) {
    final Map<String, double> out = {};
    for (final String pc in communeProvinces) {
      _communeValues[_communeKey(layer, pc, time)]?.byCode.forEach((code, m) {
        if (m.value != null) out[code] = m.value!;
      });
    }
    return out;
  }

  bool _hourReady(int index) {
    final String? time = _isoAt(index);
    if (time == null) return true;
    if (!_provinceAt.containsKey('$layerKey@$time') || !_selectionReady(time))
      return false;
    return communeProvinces.every(
        (pc) => _communeValues.containsKey(_communeKey(layerKey, pc, time)));
  }

  String? get styleUrl =>
      config.basemap == null ? null : UrlDatn.resolve(config.basemap!.styleUrl);

  Future<void> loadMap() async {
    startLoading(() => statusMap = Status.loading);
    try {
      final List<Object?> results = await Future.wait<Object?>([
        _safe(service.getConfig),
        service.getProvinceBoundaries(),
        _safe(service.getAllWeather),
        _safe(service.getWeatherTimes),
      ]);
      _setTimeline(results[3] as List<String>?);
      config = (results[0] as MapConfigModel?) ?? MapConfigModel.defaults;
      boundaries = results[1] as ProvinceBoundariesModel;
      allWeather = (results[2] as AllWeatherModel?) ?? AllWeatherModel.empty;
      if (!layers.any((l) => l.key == layerKey)) layerKey = layers.first.key;

      await _loadLayerValues(notify: false);
      _startRefresh();
      unawaited(loadAdvisories());

      if (boundaries!.isEmpty) {
        receivedNoData(() => statusMap = Status.noData);
      } else {
        finishLoading(() => statusMap = Status.loaded);
        unawaited(loadSimulationAccess());
      }
    } on DioException catch (e) {
      errorMessage = e.message ?? LocaleKeys.mapBoundaryError;
      receivedError(() => statusMap = Status.error);
    } catch (e) {
      errorMessage = LocaleKeys.mapBoundaryError;
      receivedError(() => statusMap = Status.error);
    }
  }

  Future<void> retry() => loadMap();

  Future<void> selectLayer(String key) async {
    if (key == layerKey) return;
    layerKey = key;
    layerByCode = {};
    choroplethVersion++;
    communeVersion++;
    notifyListeners();
    _ensureCommuneData();
    await _loadLayerValues();
  }

  double? valueOf(String code) {
    final double? v = layerByCode[code]?.value;
    if (v != null) return v;
    return allWeather.byCode[code]?.valueOf(layer.metricField);
  }

  Map<String, dynamic> buildChoropleth() {
    final ProvinceBoundariesModel? b = boundaries;
    if (b == null) return {'type': 'FeatureCollection', 'features': []};
    return {
      'type': 'FeatureCollection',
      'features': [
        for (final Map<String, dynamic> f in b.features) _withValue(f),
      ],
    };
  }

  Map<String, dynamic> _withValue(Map<String, dynamic> feature) {
    final Map<String, dynamic> props = Map<String, dynamic>.of(
      feature['properties'] as Map<String, dynamic>? ?? {},
    );
    props.remove('value');
    final String code = props['code'] as String? ?? '';
    final double? value = valueOf(code);
    if (value != null) props['value'] = value;
    return {
      'type': 'Feature',
      'geometry': feature['geometry'],
      'properties': props,
    };
  }

  void selectProvince(String code, double lat, double lon) {
    final ProvinceModel? province = boundaries?.byCode[code];
    if (province == null) return;
    final int token = ++_selectionToken;
    _selectionPoint = null;
    selection = MapSelectionModel(
      token: token,
      kind: MapSelectionKind.province,
      lat: lat,
      lon: lon,
      title: province.fullName ?? province.name,
      provinceCode: code,
      metrics: _provinceMetrics(code),
      observedAt: allWeather.observedAt,
      source: allWeather.source,
    );
    notifyListeners();
    _syncCommuneProvinces();
    _attachExtra(token);
  }

  void selectCommune(String code, double lat, double lon) {
    final Map<String, dynamic>? props = _communeProps(code);
    if (props == null) return;
    final String provinceCode = props['provinceCode'] as String? ??
        (code.length >= 2 ? code.substring(0, 2) : code);
    final ProvinceModel? province = boundaries?.byCode[provinceCode];
    final String name = (props['fullName'] as String?)?.isNotEmpty == true
        ? props['fullName'] as String
        : props['name'] as String? ?? code;
    final int token = ++_selectionToken;
    _selectionPoint = null;
    selection = MapSelectionModel(
      token: token,
      kind: MapSelectionKind.commune,
      lat: lat,
      lon: lon,
      title: province == null ? name : '$name · ${province.name}',
      provinceCode: provinceCode,
      communeCode: code,
      metrics: _composeMetrics(communeCode: code, provinceCode: provinceCode),
      observedAt: allWeather.observedAt,
      source: allWeather.source,
    );
    notifyListeners();
    _attachExtra(token);
    _resolveCommunePoint(token, code, lat, lon);
  }

  Future<void> _resolveCommunePoint(
      int token, String code, double lat, double lon) async {
    ReverseGeocodeModel? info;
    try {
      info = await service.reverse(lat, lon);
    } on DioException catch (_) {
      info = null;
    } catch (_) {
      info = null;
    }
    if (_isStale(token) || info == null) return;
    if (info.communeCode != null && info.communeCode != code) return;
    _selectionPoint = info.weather;
    if (!atNow) return;
    final MapSelectionModel current = selection!;
    selection = current.copyWith(
      metrics: _composeMetrics(
        point: _selectionPoint,
        communeCode: code,
        provinceCode: current.provinceCode,
        provinceFallback: current.specialZone == null,
      ),
      observedAt: info.observedAt,
    );
    notifyListeners();
  }

  Future<void> selectZone(SovereigntyZone zone, double lat, double lon) async {
    clearSuggestions();
    final int token = ++_selectionToken;
    _selectionPoint = null;
    selection = MapSelectionModel(
      token: token,
      kind: MapSelectionKind.place,
      lat: lat,
      lon: lon,
      title: zone.name,
      subtitle: zone.subtitle,
      provinceCode: zone.provinceCode,
      specialZone: zone.code,
      loading: true,
    );
    notifyListeners();

    ReverseGeocodeModel? info;
    try {
      info = await service.reverse(zone.lat, zone.lon);
    } on DioException catch (_) {
      info = null;
    } catch (_) {
      info = null;
    }
    if (_isStale(token)) return;
    _selectionPoint = info?.weather;
    selection = selection!.copyWith(
      communeCode: info?.communeCode,
      metrics: _composeMetrics(
        point: _selectionPoint,
        communeCode: info?.communeCode,
        provinceCode: zone.provinceCode,
        provinceFallback: false,
      ),
      observedAt: info?.observedAt ?? allWeather.observedAt,
      source: allWeather.source,
      loading: false,
    );
    notifyListeners();
    _attachExtra(token);
  }

  Future<void> pickSearchResult(SearchItemModel item) async {
    clearSuggestions();
    final int token = ++_selectionToken;
    _selectionPoint = null;
    selection = MapSelectionModel(
      token: token,
      kind: MapSelectionKind.place,
      lat: item.lat,
      lon: item.lon,
      title: item.name,
      subtitle: item.subtitle,
      provinceCode: item.provinceCode,
      loading: true,
    );
    notifyListeners();

    ReverseGeocodeModel? info;
    try {
      info = await service.reverse(item.lat, item.lon);
    } on DioException catch (_) {
      info = null;
    } catch (_) {
      info = null;
    }
    if (_isStale(token)) return;
    _applyPlaceInfo(token, info, item.lat, item.lon,
        fallbackCode: item.provinceCode);
  }

  Future<bool> locate() async {
    final double lat;
    final double lon;
    final double accuracy;
    try {
      final position = await LocationHelper.getFastPosition();
      lat = position.latitude;
      lon = position.longitude;
      accuracy = position.accuracy;
    } on LocationException catch (e) {
      notice = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      notice = LocaleKeys.locationFailed;
      notifyListeners();
      return false;
    }
    if (_disposed) return false;

    final int token = ++_selectionToken;
    _selectionPoint = null;
    final String? code =
        findProvinceCodeAt(boundaries?.features ?? [], lat, lon);
    final ProvinceModel? province =
        code != null ? boundaries?.byCode[code] : null;
    final WeatherMetricsModel? metrics =
        code != null ? _provinceMetrics(code) : null;
    selection = MapSelectionModel(
      token: token,
      kind: MapSelectionKind.location,
      lat: lat,
      lon: lon,
      title: LocaleKeys.mapMyLocation,
      subtitle: province?.fullName ?? province?.name,
      provinceCode: code,
      metrics: metrics,
      observedAt: allWeather.observedAt,
      source: allWeather.source,
      loading: metrics == null,
    );
    notifyListeners();
    if (metrics != null) _attachExtra(token);
    _resolveMyLocation(token, lat, lon, accuracy.round());
    return true;
  }

  Future<void> _resolveMyLocation(
      int token, double lat, double lon, int accuracy) async {
    ReverseGeocodeModel? info;
    try {
      info = await service.myLocation(lat, lon, accuracy: accuracy);
    } on DioException catch (_) {
      info = null;
    } catch (_) {
      info = null;
    }
    if (_isStale(token)) return;
    _applyPlaceInfo(token, info, lat, lon);
  }

  Future<List<double>?> regionBoundsAtCurrentLocation() async {
    try {
      final position = await LocationHelper.getFastPosition();
      return regionBoundsAt(position.latitude, position.longitude);
    } on LocationException catch (_) {
      return null;
    } catch (_) {
      return null;
    }
  }

  List<double>? regionBoundsAt(double lat, double lon) {
    final ProvinceBoundariesModel? b = boundaries;
    if (b == null) return null;
    final String? code = findProvinceCodeAt(b.features, lat, lon);
    if (code == null) return null;
    final String? region = _regionOf(b.byCode[code]);
    if (region == null) return null;

    double south = 90, west = 180, north = -90, east = -180;
    void include(double la, double lo) {
      if (la < south) south = la;
      if (la > north) north = la;
      if (lo < west) west = lo;
      if (lo > east) east = lo;
    }

    for (final ProvinceModel p in b.byCode.values) {
      if (_regionOf(p) != region) continue;
      final List<double>? box = p.bbox; // [minLon, minLat, maxLon, maxLat]
      final bool island = box != null &&
          (box[2] - box[0] > _islandSpanDegrees ||
              box[3] - box[1] > _islandSpanDegrees);
      if (box != null && !island) {
        include(box[1], box[0]);
        include(box[3], box[2]);
      } else if (p.centroidLat != null && p.centroidLon != null) {
        include(p.centroidLat!, p.centroidLon!);
      }
    }
    if (north < south || east < west) return null;
    return [south, west, north, east];
  }

  static const double _islandSpanDegrees = 4;

  String? _regionOf(ProvinceModel? p) {
    if (p == null) return null;
    final String? r = p.region;
    return (r != null && r.isNotEmpty) ? r : regionOfProvinceCode(p.code);
  }

  void clearSelection() {
    if (selection == null) return;
    _selectionToken++;
    selection = null;
    notifyListeners();
  }

  void consumeNotice() {
    notice = null;
  }

  void _applyPlaceInfo(
    int token,
    ReverseGeocodeModel? info,
    double lat,
    double lon, {
    String? fallbackCode,
  }) {
    final MapSelectionModel current = selection!;
    if (info == null) {
      final String? code = fallbackCode ??
          findProvinceCodeAt(boundaries?.features ?? [], lat, lon);
      final ProvinceModel? p = code != null ? boundaries?.byCode[code] : null;
      selection = current.copyWith(
        subtitle: current.subtitle ?? p?.name,
        provinceCode: code,
        metrics: code != null ? _provinceMetrics(code) : null,
        observedAt: allWeather.observedAt,
        source: allWeather.source,
        loading: false,
      );
      if (current.kind == MapSelectionKind.location) {
        notice = LocaleKeys.mapApproximate;
      }
      notifyListeners();
      _attachExtra(token);
      return;
    }

    final bool outside = info.insideVietnam == false && fallbackCode == null;
    final String? code = info.provinceCode ?? fallbackCode;
    final String? zone = switch (info.specialZone) {
      'HOANG_SA' => LocaleKeys.mapZoneHoangSa,
      'TRUONG_SA' => LocaleKeys.mapZoneTruongSa,
      _ => null,
    };
    _selectionPoint = outside ? null : info.weather;
    final WeatherMetricsModel? metrics = outside
        ? null
        : _composeMetrics(
            point: info.weather,
            communeCode: info.communeCode,
            provinceCode: code,
            provinceFallback: info.specialZone == null,
          );
    final String title = current.kind == MapSelectionKind.place
        ? current.title
        : (sovereigntyZoneByCode(info.specialZone)?.name ??
            info.location ??
            info.displayName ??
            LocaleKeys.mapSelectedPlace);
    selection = current.copyWith(
      title: title,
      subtitle: current.subtitle ?? zone ?? info.location,
      provinceCode: code,
      communeCode: info.communeCode,
      specialZone: info.specialZone,
      metrics: metrics,
      observedAt: info.observedAt ?? allWeather.observedAt,
      source: allWeather.source,
      loading: false,
      outsideVietnam: outside,
    );
    notifyListeners();
    if (!outside) _attachExtra(token);
  }

  WeatherMetricsModel? _provinceMetrics(String code) {
    final WeatherMetricsModel? base = allWeather.byCode[code];
    final double? uv = _extraLayers['uv']?[code]?.value;
    final double? pressure = _extraLayers['pressure']?[code]?.value;
    if (base == null && uv == null && pressure == null) return null;
    return (base ?? const WeatherMetricsModel())
        .withExtra(uvIndex: uv, pressure: pressure);
  }

  WeatherMetricsModel? _composeMetrics({
    WeatherMetricsModel? point,
    String? communeCode,
    String? provinceCode,
    bool provinceFallback = true,
  }) {
    final WeatherMetricsModel? commune =
        communeCode != null && provinceCode != null
            ? _communeLayerMetrics(communeCode, provinceCode)
            : null;
    final WeatherMetricsModel? province =
        provinceFallback && provinceCode != null
            ? _provinceMetrics(provinceCode)
            : null;
    final WeatherMetricsModel merged = (point ?? const WeatherMetricsModel())
        .mergeMissing(commune)
        .mergeMissing(province);
    return merged.isEmpty ? null : merged;
  }

  WeatherMetricsModel? _communeLayerMetrics(
    String communeCode,
    String provinceCode, {
    String? time,
  }) {
    final Map<String, LayerValueModel?> byLayer = {
      for (final String k in _communeMetricLayerKeys)
        k: _communeValues[_communeKey(k, provinceCode, time)]
            ?.byCode[communeCode],
    };
    final WeatherMetricsModel m = WeatherMetricsModel.fromLayers(byLayer);
    return m.isEmpty ? null : m;
  }

  Future<void> _attachExtra(int token) async {
    if (!atNow) return _refreshSelectionForTime();
    final MapSelectionModel? start = selection;
    if (start == null) return;
    final String? commune = start.communeCode;
    final String? province = start.provinceCode;
    await Future.wait<void>([
      _ensureExtraLayers(),
      if (commune != null && province != null)
        _ensureCommuneLayers(province, _communeDetailLayerKeys),
    ]);
    if (_isStale(token)) return;
    final MapSelectionModel current = selection!;
    if (current.loading || current.provinceCode == null) return;
    final WeatherMetricsModel? metrics = _composeMetrics(
      point: _selectionPoint,
      communeCode: current.communeCode,
      provinceCode: current.provinceCode,
      provinceFallback: current.specialZone == null,
    );
    if (metrics == null) return;
    selection = current.copyWith(metrics: metrics);
    notifyListeners();
  }

  Future<void> _ensureExtraLayers() {
    final DateTime? at = _extraLoadedAt;
    if (at != null && DateTime.now().difference(at) < refreshInterval) {
      return Future.value();
    }
    return _extraLoading ??=
        _loadExtraLayers().whenComplete(() => _extraLoading = null);
  }

  Future<void> _loadExtraLayers() async {
    for (final String key in _extraLayerKeys) {
      try {
        final LayerValuesModel res = await service.getLayerWeather(key);
        _extraLayers[key] = res.byCode;
      } on DioException catch (_) {
      } catch (_) {
        // Giữ số liệu cũ nếu có.
      }
    }
    _extraLoadedAt = DateTime.now();
  }

  bool _isStale(int token) =>
      _disposed || selection == null || selection!.token != token;

  void updateViewport({required double zoom, required List<double> bbox}) {
    _zoom = zoom;
    _viewBbox = bbox;
    _syncCommuneProvinces();
  }

  Map<String, dynamic> buildCommunes() {
    final List<Map<String, dynamic>> features = [];
    for (final String pc in communeProvinces) {
      final CommuneBoundariesModel? geo = _communeGeo[pc];
      if (geo == null) continue;
      final Map<String, LayerValueModel>? values =
          _communeValues[_communeKey(layerKey, pc, null)]?.byCode;
      for (final Map<String, dynamic> f in geo.features) {
        final Map<String, dynamic> props = Map<String, dynamic>.of(
          f['properties'] as Map<String, dynamic>? ?? {},
        );
        props.remove('value');
        final double? value = values?[props['code'] as String? ?? '']?.value;
        if (value != null) props['value'] = value;
        features.add({
          'type': 'Feature',
          'geometry': f['geometry'],
          'properties': props,
        });
      }
    }
    return {'type': 'FeatureCollection', 'features': features};
  }

  Map<String, dynamic>? _communeProps(String code) {
    for (final CommuneBoundariesModel geo in _communeGeo.values) {
      for (final Map<String, dynamic> f in geo.features) {
        final Map<String, dynamic>? props =
            f['properties'] as Map<String, dynamic>?;
        if (props?['code'] == code) return props;
      }
    }
    return null;
  }

  void _syncCommuneProvinces() {
    final List<String> wanted = _computeCommuneProvinces();
    _wantedCommuneProvinces = wanted;
    _ensureCommuneData();
    _refreshShownCommunes();
  }

  List<String> _computeCommuneProvinces() {
    // Đang xem kết quả mô phỏng: chỉ tô tỉnh mô phỏng, không hiện lớp xã.
    if (simOverlayRegion != null) return [];
    final ProvinceBoundariesModel? b = boundaries;
    final List<double>? view = _viewBbox;
    if (b == null) return [];
    final List<String> codes = [];
    if (view != null && _zoom >= config.communeMinZoom) {
      final double cLon = (view[0] + view[2]) / 2;
      final double cLat = (view[1] + view[3]) / 2;
      final List<ProvinceModel> inView = b.byCode.values
          .where((p) => p.bbox != null && bboxIntersects(p.bbox!, view))
          .toList()
        ..sort((a, c) => bboxCenterDistance2(a.bbox!, cLat, cLon)
            .compareTo(bboxCenterDistance2(c.bbox!, cLat, cLon)));
      codes.addAll(inView.take(maxCommuneProvinces).map((p) => p.code));
    }
    final String? selected = selection?.provinceCode;
    if (selected != null &&
        _zoom >= selectedProvinceCommuneZoom &&
        !codes.contains(selected)) {
      codes.add(selected);
    }
    codes.sort();
    return codes;
  }

  void _ensureCommuneData() {
    final String key = layerKey;
    final String? time = _timeIso;
    for (final String pc in _wantedCommuneProvinces) {
      _loadCommuneGeo(pc);
      // Số liệu còn mới trong cache thì lớp xã trên bản đồ đã có rồi: không
      // gửi lại GeoJSON (trước đây mỗi lần dừng kéo đều gửi lại cả MB).
      if (_communeFresh(key, pc, null) &&
          (time == null || _communeFresh(key, pc, time))) {
        continue;
      }
      _loadCommuneValues(key, pc).then((_) {
        if (_disposed || key != layerKey || !communeProvinces.contains(pc))
          return;
        _bumpCommunes();
      });
      if (time == null) continue;
      _loadCommuneValues(key, pc, time: time).then((_) {
        if (_disposed ||
            key != layerKey ||
            time != _timeIso ||
            !communeProvinces.contains(pc)) {
          return;
        }
        colorVersion++;
        notifyListeners();
      });
    }
  }

  void _refreshShownCommunes() {
    final List<String> shown =
        _wantedCommuneProvinces.where(_communeGeo.containsKey).toList();
    if (shown.join(',') == communeProvinces.join(',')) return;
    communeProvinces = shown;
    _bumpCommunes();
  }

  /// Gộp các lần đổi lớp phường / xã (mỗi tỉnh về ranh giới, số liệu lúc một
  /// khác nhau) thành một lần gửi GeoJSON sang bản đồ: mỗi lần gửi là cả
  /// trăm KB / tỉnh, gửi liền nhiều lần làm khựng khi kéo / phóng to.
  /// Tỉnh nào đã có lớp xã (tô mờ tỉnh) nằm trong biểu thức độ mờ nên chỉ
  /// cần tăng [colorVersion], không gửi lại ranh giới tỉnh.
  void _bumpCommunes() {
    if (_communeBump?.isActive ?? false) return;
    _communeBump = Timer(communeBatchDelay, () {
      if (_disposed) return;
      communeVersion++;
      colorVersion++;
      notifyListeners();
    });
  }

  Future<void> _loadCommuneGeo(String provinceCode) async {
    if (_communeGeo.containsKey(provinceCode) ||
        _communeGeoPending.contains(provinceCode)) {
      return;
    }
    final DateTime? failedAt = _communeGeoFailedAt[provinceCode];
    if (failedAt != null &&
        DateTime.now().difference(failedAt) < const Duration(seconds: 30)) {
      return;
    }
    _communeGeoPending.add(provinceCode);
    try {
      _communeGeo[provinceCode] =
          await service.getCommuneBoundaries(provinceCode);
    } on DioException catch (_) {
      _communeGeoFailedAt[provinceCode] = DateTime.now();
    } catch (_) {
      _communeGeoFailedAt[provinceCode] = DateTime.now();
    } finally {
      _communeGeoPending.remove(provinceCode);
    }
    if (_disposed) return;
    _refreshShownCommunes();
  }

  bool _communeFresh(String layer, String provinceCode, String? time) =>
      _communeValues[_communeKey(layer, provinceCode, time)]
          ?.isFresh(refreshInterval) ??
      false;

  static String _communeKey(String layer, String provinceCode, String? time) =>
      time == null ? '$layer:$provinceCode' : '$layer:$provinceCode@$time';

  Future<void> _loadCommuneValues(String layer, String provinceCode,
      {String? time}) {
    final String key = _communeKey(layer, provinceCode, time);
    final _LayerCache? hit = _communeValues[key];
    if (hit != null && hit.isFresh(refreshInterval)) return Future.value();
    return _communeValuesPending[key] ??= (() async {
      try {
        final LayerValuesModel res = await service.getLayerWeather(
          layer,
          commune: true,
          province: provinceCode,
          time: time,
        );
        _communeValues[key] = _LayerCache(DateTime.now(), res.byCode);
      } on DioException catch (_) {
        _communeValues[key] =
            _LayerCache.retrySoon(hit?.byCode, refreshInterval);
      } catch (_) {
        _communeValues[key] =
            _LayerCache.retrySoon(hit?.byCode, refreshInterval);
      }
    })()
        // Như _ensureProvinceAt: không trả future của chính mình cho whenComplete.
        .whenComplete(() {
      _communeValuesPending.remove(key);
    });
  }

  Future<void> _ensureCommuneLayers(String provinceCode, List<String> layers,
          {String? time}) =>
      Future.wait<void>(
          layers.map((k) => _loadCommuneValues(k, provinceCode, time: time)));

  void _setTimeline(List<String>? iso) {
    final String? keep = _timeIso;
    final List<String> list = (iso ?? <String>[]).take(timelineHours).toList();
    _timelineIso = list;
    timeline = [for (final String t in list) DateTime.parse(t).toLocal()];
    final int i = keep == null ? 0 : list.indexOf(keep);
    timeIndex = i < 0 ? 0 : i;
  }

  void togglePlay() => playing ? pause() : play();

  void play() {
    if (playing || timeline.length < 2) return;
    playing = true;
    phase = 0;
    _holdMs = 0;
    _clock
      ..reset()
      ..start();
    _lastMs = 0;
    notifyListeners();
    _prefetchAll();
    _playTimer?.cancel();
    _playTimer = Timer.periodic(playTick, (_) => _tick());
  }

  void pause() {
    if (!playing) return;
    playing = false;
    _playTimer?.cancel();
    _clock.stop();
    // Dừng giữa hai giờ: về mốc gần nhất.
    final bool forward = phase >= 0.5;
    phase = 0;
    if (forward) {
      _goTo(timeIndex + 1);
    } else {
      colorVersion++;
    }
    notifyListeners();
  }

  Future<void> seek(int index) {
    if (playing) {
      playing = false;
      _playTimer?.cancel();
      _clock.stop();
    }
    if (phase != 0) {
      phase = 0;
      colorVersion++;
    }
    notifyListeners();
    return _goTo(index);
  }

  void _tick() {
    if (!playing || _disposed) return;
    final int now = _clock.elapsedMilliseconds;
    final int dt = now - _lastMs;
    _lastMs = now;
    final int next = timeIndex + 1;
    if (next >= timeline.length) {
      // Dừng ở giờ cuối một nhịp giờ rồi quay vòng về "Bây giờ".
      _holdMs += dt;
      if (_holdMs < playStep.inMilliseconds) return;
      _holdMs = 0;
      _goTo(0);
      return;
    }
    // Chưa có số liệu giờ kế tiếp: đứng chờ ở mốc hiện tại.
    if (!_hourReady(next)) {
      _prefetch(next);
      return;
    }
    phase += dt / playStep.inMilliseconds;
    if (phase >= 1) {
      phase = 0;
      _goTo(next);
    }
    colorVersion++;
    notifyListeners();
  }

  void _prefetchAll() {
    for (int i = 1; i < _timelineIso.length; i++) {
      _prefetch(i);
    }
  }

  void _prefetch(int index) {
    final String? time = _isoAt(index);
    if (time == null) return;
    _ensureProvinceAt(layerKey, time);
    for (final String pc in communeProvinces) {
      _loadCommuneValues(layerKey, pc, time: time);
    }
    _ensureSelectionAt(time);
  }

  Future<void> _goTo(int index) async {
    if (timeline.isEmpty) return;
    final int i = index.clamp(0, timeline.length - 1);
    if (i == timeIndex) return;
    timeIndex = i;
    colorVersion++;
    notifyListeners();
    _ensureCommuneData();
    await Future.wait<void>([_loadHourColors(), _refreshSelectionForTime()]);
  }

  Future<void> _loadHourColors() async {
    final String key = layerKey;
    final String? time = _timeIso;
    if (time == null) return;
    await Future.wait<void>([
      _ensureProvinceAt(key, time),
      for (final String pc in communeProvinces)
        _loadCommuneValues(key, pc, time: time),
    ]);
    if (_disposed || key != layerKey || time != _timeIso) return;
    colorVersion++;
    notifyListeners();
  }

  Future<void> _ensureProvinceAt(String layer, String time) {
    final String key = '$layer@$time';
    if (_provinceAt.containsKey(key)) return Future.value();
    return _provinceAtPending[key] ??= (() async {
      try {
        _provinceAt[key] =
            (await service.getLayerWeather(layer, time: time)).byCode;
      } on DioException catch (_) {
        // Giờ này không tô màu (để khi phát không đứng chờ); làm mới sẽ thử lại.
        _provinceAt[key] = {};
      } catch (_) {
        _provinceAt[key] = {};
      }
    })()
        // Thân hàm dạng khối: remove() trả về chính future này, nếu trả nó cho
        // whenComplete thì future tự chờ chính nó và không bao giờ xong.
        .whenComplete(() {
      _provinceAtPending.remove(key);
    });
  }

  Future<void> _refreshSelectionForTime() async {
    final MapSelectionModel? start = selection;
    if (start == null ||
        start.loading ||
        start.outsideVietnam ||
        start.provinceCode == null) {
      return;
    }
    final int token = start.token;
    final String province = start.provinceCode!;
    final String? commune = start.communeCode;
    final String? time = _timeIso;
    if (time == null) {
      await Future.wait<void>([
        _ensureExtraLayers(),
        if (commune != null)
          _ensureCommuneLayers(province, _communeDetailLayerKeys),
      ]);
      if (_isStale(token) || _timeIso != null) return;
      final WeatherMetricsModel? metrics = _composeMetrics(
        point: _selectionPoint,
        communeCode: commune,
        provinceCode: province,
        provinceFallback: start.specialZone == null,
      );
      if (metrics == null) return;
      selection = selection!.copyWith(metrics: metrics);
      notifyListeners();
      return;
    }
    await _ensureSelectionAt(time);
    if (_isStale(token)) return;
    _applySelectionHour();
  }

  Future<void> _ensureSelectionAt(String time) {
    final MapSelectionModel? s = selection;
    final String? province = s?.provinceCode;
    if (s == null || province == null) return Future.value();
    return Future.wait<void>([
      for (final String k in _communeMetricLayerKeys)
        _ensureProvinceAt(k, time),
      if (s.communeCode != null)
        _ensureCommuneLayers(province, _communeMetricLayerKeys, time: time),
    ]);
  }

  bool _selectionReady(String time) {
    final MapSelectionModel? s = selection;
    final String? province = s?.provinceCode;
    if (s == null || province == null || s.loading || s.outsideVietnam)
      return true;
    if (!_communeMetricLayerKeys
        .every((k) => _provinceAt.containsKey('$k@$time'))) return false;
    return s.communeCode == null ||
        _communeMetricLayerKeys.every(
            (k) => _communeValues.containsKey(_communeKey(k, province, time)));
  }

  void _applySelectionHour() {
    final MapSelectionModel? start = selection;
    final String? time = _timeIso;
    if (start == null || time == null || start.provinceCode == null) return;
    if (start.loading || start.outsideVietnam || !_selectionReady(time)) return;
    final String province = start.provinceCode!;
    final String? commune = start.communeCode;
    final WeatherMetricsModel? byCommune = commune != null
        ? _communeLayerMetrics(commune, province, time: time)
        : null;
    final WeatherMetricsModel byProvince = WeatherMetricsModel.fromLayers({
      for (final String k in _communeMetricLayerKeys)
        k: _provinceAt['$k@$time']?[province],
    });
    final WeatherMetricsModel merged =
        (byCommune ?? const WeatherMetricsModel()).mergeMissing(
      start.specialZone == null ? byProvince : null,
    );
    if (merged.isEmpty) return;
    final int hour = timeline[timeIndex].hour;
    selection = selection!.copyWith(
      metrics: merged.mergeMissing(
        WeatherMetricsModel(
          weatherCode: approxWeatherCode(
              rain: merged.precipitation, cloud: merged.cloudCover),
          isDay: hour >= 6 && hour < 18,
        ),
      ),
    );
    notifyListeners();
  }

  Future<void> suggest(String query, {double? lat, double? lon}) async {
    final String q = query.trim();
    final int token = ++_searchToken;
    if (q.length < searchMinLength) {
      clearSuggestions();
      return;
    }
    searching = true;
    searchCompleted = false;
    notifyListeners();

    bool shownLocal = false;
    bool fullDone = false;
    final Future<void> local =
        service.suggest(q, lat: lat, lon: lon, localOnly: true).then((res) {
      if (token != _searchToken || fullDone || res.items.isEmpty || _disposed) {
        return;
      }
      shownLocal = true;
      suggestions = res.items;
      notifyListeners();
    }).catchError((Object _) {});

    try {
      final SearchResponseModel res =
          await service.suggest(q, lat: lat, lon: lon);
      fullDone = true;
      if (token != _searchToken || _disposed) return;
      suggestions = res.items;
    } on DioException catch (_) {
      await local;
      if (token != _searchToken || _disposed) return;
      if (!shownLocal) suggestions = [];
    } catch (_) {
      await local;
      if (token != _searchToken || _disposed) return;
      if (!shownLocal) suggestions = [];
    }
    searching = false;
    searchCompleted = true;
    notifyListeners();
  }

  Future<void> search(String query) async {
    final String q = query.trim();
    if (q.length < searchMinLength) return;
    final int token = ++_searchToken;
    searching = true;
    searchCompleted = false;
    notifyListeners();
    try {
      final SearchResponseModel res = await service.search(q);
      if (token != _searchToken || _disposed) return;
      suggestions = res.items;
    } on DioException catch (_) {
      if (token != _searchToken || _disposed) return;
      suggestions = [];
    } catch (_) {
      if (token != _searchToken || _disposed) return;
      suggestions = [];
    }
    searching = false;
    searchCompleted = true;
    notifyListeners();
  }

  void clearSuggestions() {
    _searchToken++;
    if (suggestions.isEmpty && !searching && !searchCompleted) return;
    suggestions = [];
    searching = false;
    searchCompleted = false;
    notifyListeners();
  }

  Future<void> _loadLayerValues({bool notify = true}) async {
    final String key = layerKey;
    Map<String, LayerValueModel> values = {};
    try {
      values = (await service.getLayerWeather(key)).byCode;
    } on DioException catch (_) {
      // Lấy từ /map/weather/all thay thế (valueOf).
    } catch (_) {
      // Như trên.
    }
    if (_disposed || key != layerKey) return;
    layerByCode = values;
    choroplethVersion++;
    colorVersion++;
    if (notify) notifyListeners();
    if (!atNow) await _loadHourColors();
  }

  void _startRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(refreshInterval, (_) => _refresh());
  }

  Future<void> _refresh() async {
    unawaited(loadAdvisories());
    final AllWeatherModel? all = await _safe(service.getAllWeather);
    final List<String>? times = await _safe(service.getWeatherTimes);
    if (_disposed) return;
    if (all != null) allWeather = all;
    if (times != null && times.isNotEmpty) _setTimeline(times);
    _provinceAt.clear();
    _extraLoadedAt = null;
    _communeValues.clear();
    _ensureCommuneData();
    await _loadLayerValues();
  }

  Future<T?> _safe<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (_) {
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    final String? overlay = simOverlayRegion;
    if (overlay != _lastSimOverlay) {
      _lastSimOverlay = overlay;
      colorVersion++;
      _syncCommuneProvinces();
    }
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _refreshTimer?.cancel();
    _playTimer?.cancel();
    _communeBump?.cancel();
    disposeSimulation();
    super.dispose();
  }
}

class _LayerCache {
  final DateTime at;
  final Map<String, LayerValueModel> byCode;

  const _LayerCache(this.at, this.byCode);

  factory _LayerCache.retrySoon(
      Map<String, LayerValueModel>? previous, Duration ttl) {
    return _LayerCache(
      DateTime.now().subtract(ttl).add(const Duration(minutes: 1)),
      previous ?? {},
    );
  }

  bool isFresh(Duration ttl) => DateTime.now().difference(at) < ttl;
}

Map<String, List<String>> kRegionByProvinceCode = {
  'Miền Bắc': [
    '01',
    '04',
    '08',
    '11',
    '12',
    '14',
    '15',
    '19',
    '20',
    '22',
    '24',
    '25',
    '31',
    '33',
    '37'
  ],
  'Miền Trung': ['38', '40', '42', '44', '46', '48', '51', '56'],
  'Tây Nguyên': ['52', '66', '68'],
  'Miền Nam': ['75', '79', '80', '82', '86', '91', '92', '96'],
};

String? regionOfProvinceCode(String code) {
  for (final MapEntry<String, List<String>> e
      in kRegionByProvinceCode.entries) {
    if (e.value.contains(code)) return e.key;
  }
  return null;
}

bool bboxIntersects(List<double> a, List<double> b) =>
    a[0] <= b[2] && a[2] >= b[0] && a[1] <= b[3] && a[3] >= b[1];

double bboxCenterDistance2(List<double> box, double lat, double lon) {
  final double dLon = (box[0] + box[2]) / 2 - lon;
  final double dLat = (box[1] + box[3]) / 2 - lat;
  return dLon * dLon + dLat * dLat;
}

String? findProvinceCodeAt(
  List<Map<String, dynamic>> features,
  double lat,
  double lon,
) {
  for (final Map<String, dynamic> f in features) {
    final Map<String, dynamic>? geometry =
        f['geometry'] as Map<String, dynamic>?;
    final Map<String, dynamic>? props =
        f['properties'] as Map<String, dynamic>?;
    if (geometry == null || props == null) continue;
    final List<dynamic> coords =
        geometry['coordinates'] as List<dynamic>? ?? [];
    final bool inside = switch (geometry['type']) {
      'Polygon' => _inPolygon(coords, lat, lon),
      'MultiPolygon' =>
        coords.any((poly) => _inPolygon(poly as List<dynamic>, lat, lon)),
      _ => false,
    };
    if (inside) return props['code'] as String?;
  }
  return null;
}

bool _inPolygon(List<dynamic> rings, double lat, double lon) {
  if (rings.isEmpty || !_inRing(rings.first as List<dynamic>, lat, lon)) {
    return false;
  }
  for (final dynamic hole in rings.skip(1)) {
    if (_inRing(hole as List<dynamic>, lat, lon)) return false;
  }
  return true;
}

bool _inRing(List<dynamic> ring, double lat, double lon) {
  bool inside = false;
  for (int i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final List<dynamic> a = ring[i] as List<dynamic>;
    final List<dynamic> b = ring[j] as List<dynamic>;
    final double xi = (a[0] as num).toDouble();
    final double yi = (a[1] as num).toDouble();
    final double xj = (b[0] as num).toDouble();
    final double yj = (b[1] as num).toDouble();
    final bool crosses = (yi > lat) != (yj > lat) &&
        lon < (xj - xi) * (lat - yi) / (yj - yi) + xi;
    if (crosses) inside = !inside;
  }
  return inside;
}
