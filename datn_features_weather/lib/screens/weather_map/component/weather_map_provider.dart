import 'dart:async';

import 'package:datn_utilities/index.dart';

import '../model/map_config_model.dart';
import '../model/map_place_model.dart';
import '../model/map_selection_model.dart';
import '../model/map_weather_model.dart';
import '../model/province_boundary_model.dart';
import '../util/weather_map_util.dart';
import 'weather_map_service.dart';

/// Provider màn Bản đồ thời tiết, cùng luồng gọi API với trang Bản đồ của web:
/// - Mở màn: /map/config + /map/boundaries/provinces + /map/weather/all, sau đó
///   /map/weather (lớp đang chọn) để tô màu 34 tỉnh.
/// - Tỉnh chưa có giá trị lớp thì lấy chỉ số tương ứng ở /map/weather/all.
/// - Bấm tỉnh: chỉ số hiện tại của tỉnh; tìm kiếm: /geo/search/suggest ->
///   /geo/reverse; định vị: /geo/my-location.
/// - Mức xã/phường (như web): từ zoom `communeMinZoom` tải ranh giới xã của tối đa
///   6 tỉnh trong khung nhìn (/map/boundaries/provinces/{code}/communes) và giá trị
///   lớp theo xã (/map/weather?level=commune&province=); bấm xã -> thời tiết
///   tại xã (/geo/reverse + lớp xã feelsLike/uv/pressure).
/// - Tải lại thời tiết mỗi 10 phút (backend cập nhật 15 phút/lần).
class WeatherMapProvider extends BaseRepository<WeatherMapService> {
  WeatherMapProvider(super.service);

  static const Duration refreshInterval = Duration(minutes: 10);
  static const int searchMinLength = 2;

  /// Lớp phụ dùng cho ô "Chỉ số UV" / "Áp suất" của bảng chi tiết
  /// (/map/weather/all không có 2 chỉ số này).
  static const List<String> _extraLayerKeys = ['uv', 'pressure'];

  /// Số tỉnh tối đa được tải lớp xã cùng lúc (MAX_COMMUNE_PROVINCES của web).
  static const int maxCommuneProvinces = 6;

  /// Tỉnh đang chọn vẫn hiện lớp xã từ mức zoom này (như web).
  static const double selectedProvinceCommuneZoom = 7;

  /// Lớp xã dùng bổ sung cho bảng chi tiết của một xã/phường.
  static const List<String> _communeDetailLayerKeys = ['feelsLike', 'uv', 'pressure'];

  /// Mọi lớp có thể đã tải theo xã (để dựng chỉ số của xã).
  static const List<String> _communeMetricLayerKeys = [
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
  Map<String, LayerValueModel> layerByCode = const {};

  /// Tăng mỗi khi màu tô tỉnh cần vẽ lại (đổi lớp / có số liệu mới).
  int choroplethVersion = 0;

  /// Tỉnh đang hiển thị lớp xã/phường (đã có ranh giới).
  List<String> communeProvinces = const [];

  /// Tăng mỗi khi lớp xã/phường cần vẽ lại.
  int communeVersion = 0;

  MapSelectionModel? selection;
  List<SearchItemModel> suggestions = const [];
  bool searching = false;
  bool searchCompleted = false;

  /// Thông báo một lần cho UI (lỗi định vị, dữ liệu gần đúng...).
  String? notice;

  final Map<String, CommuneBoundariesModel> _communeGeo = {};
  final Set<String> _communeGeoPending = {};
  final Map<String, DateTime> _communeGeoFailedAt = {};
  final Map<String, _LayerCache> _communeValues = {};
  final Map<String, Future<void>> _communeValuesPending = {};
  List<String> _wantedCommuneProvinces = const [];
  double _zoom = 0;
  List<double>? _viewBbox;

  /// Thời tiết tại điểm của lựa chọn hiện tại (/geo/reverse, mức xã).
  WeatherMetricsModel? _selectionPoint;

  final Map<String, Map<String, LayerValueModel>> _extraLayers = {};
  DateTime? _extraLoadedAt;
  Future<void>? _extraLoading;
  Timer? _refreshTimer;
  int _selectionToken = 0;
  int _searchToken = 0;
  bool _disposed = false;

  List<MapLayerModel> get layers => config.layers;

  MapLayerModel get layer => layers.firstWhere(
        (l) => l.key == layerKey,
        orElse: () => layers.first,
      );

  bool get hasBasemap => config.basemap != null;

  /// URL tuyệt đối của style bản đồ nền; null -> dùng style tối giản.
  String? get styleUrl =>
      config.basemap == null ? null : UrlDatn.resolve(config.basemap!.styleUrl);

  Future<void> loadMap() async {
    startLoading(() => statusMap = Status.loading);
    try {
      final List<Object?> results = await Future.wait<Object?>([
        _safe(service.getConfig),
        service.getProvinceBoundaries(),
        _safe(service.getAllWeather),
      ]);
      config = (results[0] as MapConfigModel?) ?? MapConfigModel.defaults;
      boundaries = results[1] as ProvinceBoundariesModel;
      allWeather = (results[2] as AllWeatherModel?) ?? AllWeatherModel.empty;
      if (!layers.any((l) => l.key == layerKey)) layerKey = layers.first.key;

      await _loadLayerValues(notify: false);
      _startRefresh();

      if (boundaries!.isEmpty) {
        receivedNoData(() => statusMap = Status.noData);
      } else {
        finishLoading(() => statusMap = Status.loaded);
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

  /// Đổi lớp tô màu (Nhiệt độ / Mây / Gió / Lượng mưa).
  Future<void> selectLayer(String key) async {
    if (key == layerKey) return;
    layerKey = key;
    layerByCode = const {};
    choroplethVersion++;
    communeVersion++;
    notifyListeners();
    _ensureCommuneData();
    await _loadLayerValues();
  }

  /// Giá trị tô màu của tỉnh (getProvinceValue của web).
  double? valueOf(String code) {
    final double? v = layerByCode[code]?.value;
    if (v != null) return v;
    return allWeather.byCode[code]?.valueOf(layer.metricField);
  }

  /// GeoJSON tỉnh kèm thuộc tính `value` của lớp đang chọn cho MapLibre.
  Map<String, dynamic> buildChoropleth() {
    final ProvinceBoundariesModel? b = boundaries;
    if (b == null) return const {'type': 'FeatureCollection', 'features': []};
    return {
      'type': 'FeatureCollection',
      'features': [
        for (final Map<String, dynamic> f in b.features)
          _withValue(f),
      ],
    };
  }

  Map<String, dynamic> _withValue(Map<String, dynamic> feature) {
    final Map<String, dynamic> props = Map<String, dynamic>.of(
      feature['properties'] as Map<String, dynamic>? ?? const {},
    );
    props.remove('value');
    final String code = props['code'] as String? ?? '';
    final double? value = valueOf(code);
    if (value != null) props['value'] = value;
    if (communeProvinces.contains(code)) props['covered'] = true;
    return {
      'type': 'Feature',
      'geometry': feature['geometry'],
      'properties': props,
    };
  }

  // ---------------------------------------------------------------------------
  // Lựa chọn
  // ---------------------------------------------------------------------------

  /// Bấm vào một tỉnh trên bản đồ (UC1.4).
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

  /// Bấm vào một xã/phường (lớp xã hiện từ zoom `communeMinZoom`): hiện ngay số
  /// liệu của xã đã có (giá trị lớp theo xã + tỉnh), sau đó lấy thời tiết tại
  /// xã qua /geo/reverse và các lớp xã còn thiếu.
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

  Future<void> _resolveCommunePoint(int token, String code, double lat, double lon) async {
    ReverseGeocodeModel? info;
    try {
      info = await service.reverse(lat, lon);
    } on DioException catch (_) {
      info = null;
    } catch (_) {
      info = null;
    }
    if (_isStale(token) || info == null) return;
    // Điểm bấm nằm sát ranh giới, backend xác định xã khác: không trộn số liệu.
    if (info.communeCode != null && info.communeCode != code) return;
    _selectionPoint = info.weather;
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

  /// Bấm vào quần đảo Hoàng Sa / Trường Sa: tên quần đảo + thời tiết tại
  /// quần đảo (/geo/reverse tại điểm biển của backend), không dùng số liệu đất
  /// liền của Đà Nẵng / Khánh Hòa.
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

  /// Chọn một kết quả tìm kiếm: ghim tại điểm rồi tra ngược để lấy thời tiết.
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
    _applyPlaceInfo(token, info, item.lat, item.lon, fallbackCode: item.provinceCode);
  }

  /// Vị trí của tôi. Để phản hồi nhanh:
  /// 1. Lấy vị trí đã biết gần nhất / định vị độ chính xác trung bình.
  /// 2. Hiện ngay ghim + số liệu của tỉnh chứa điểm (từ /map/weather/all đã tải).
  /// 3. Gọi /geo/my-location chạy nền, có kết quả thì cập nhật tên phường/xã
  ///    và thời tiết tại điểm.
  /// Trả về khi đã có toạ độ; false khi không định vị được ([notice] chứa lý do).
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
        findProvinceCodeAt(boundaries?.features ?? const [], lat, lon);
    final ProvinceModel? province = code != null ? boundaries?.byCode[code] : null;
    final WeatherMetricsModel? metrics = code != null ? _provinceMetrics(code) : null;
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

  Future<void> _resolveMyLocation(int token, double lat, double lon, int accuracy) async {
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

  /// Khung (south, west, north, east) của miền - Bắc / Trung / Tây Nguyên / Nam -
  /// chứa vị trí hiện tại, để mở màn bản đồ ở đúng miền người dùng đang đứng.
  /// Không định vị được / ngoài Việt Nam thì trả null (giữ khung cả nước).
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

  /// Gộp khung các tỉnh cùng miền với tỉnh chứa điểm. Tỉnh có quần đảo xa bờ
  /// (khung rộng hơn [_islandSpanDegrees], vd. Đà Nẵng có Hoàng Sa, Khánh Hòa có
  /// Trường Sa) chỉ tính tâm tỉnh để khung không kéo ra biển.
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
          (box[2] - box[0] > _islandSpanDegrees || box[3] - box[1] > _islandSpanDegrees);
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
      // Không kết nối được service1: suy ra tỉnh theo ranh giới đã tải.
      final String? code = fallbackCode ??
          findProvinceCodeAt(boundaries?.features ?? const [], lat, lon);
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

  /// Chỉ số của lựa chọn, ưu tiên mức chi tiết nhất: thời tiết tại điểm
  /// (/geo/reverse, theo xã) -> giá trị các lớp theo xã -> chỉ số của tỉnh.
  /// [provinceFallback] = false với quần đảo: không lấy số liệu đất liền của
  /// tỉnh quản lý bù vào.
  WeatherMetricsModel? _composeMetrics({
    WeatherMetricsModel? point,
    String? communeCode,
    String? provinceCode,
    bool provinceFallback = true,
  }) {
    final WeatherMetricsModel? commune = communeCode != null && provinceCode != null
        ? _communeLayerMetrics(communeCode, provinceCode)
        : null;
    final WeatherMetricsModel? province = provinceFallback && provinceCode != null
        ? _provinceMetrics(provinceCode)
        : null;
    final WeatherMetricsModel merged = (point ?? const WeatherMetricsModel())
        .mergeMissing(commune)
        .mergeMissing(province);
    return merged.isEmpty ? null : merged;
  }

  WeatherMetricsModel? _communeLayerMetrics(String communeCode, String provinceCode) {
    final Map<String, LayerValueModel?> byLayer = {
      for (final String k in _communeMetricLayerKeys)
        k: _communeValues['$k:$provinceCode']?.byCode[communeCode],
    };
    final WeatherMetricsModel m = WeatherMetricsModel.fromLayers(byLayer);
    return m.isEmpty ? null : m;
  }

  /// Bổ sung UV / áp suất của tỉnh (GET /map/weather?layer=uv|pressure) và,
  /// với lựa chọn mức xã, cảm giác / UV / áp suất theo xã.
  Future<void> _attachExtra(int token) async {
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
    return _extraLoading ??= _loadExtraLayers().whenComplete(() => _extraLoading = null);
  }

  Future<void> _loadExtraLayers() async {
    for (final String key in _extraLayerKeys) {
      try {
        final LayerValuesModel res = await service.getLayerWeather(key);
        _extraLayers[key] = res.byCode;
      } on DioException catch (_) {
        // Lớp bị tắt trong cấu hình (400) hoặc lỗi mạng: ô hiển thị '--'.
      } catch (_) {
        // Giữ số liệu cũ nếu có.
      }
    }
    _extraLoadedAt = DateTime.now();
  }

  bool _isStale(int token) =>
      _disposed || selection == null || selection!.token != token;

  // ---------------------------------------------------------------------------
  // Mức xã/phường
  // ---------------------------------------------------------------------------

  /// Gọi khi bản đồ dừng di chuyển: [bbox] = [minLon, minLat, maxLon, maxLat].
  void updateViewport({required double zoom, required List<double> bbox}) {
    _zoom = zoom;
    _viewBbox = bbox;
    _syncCommuneProvinces();
  }

  /// GeoJSON xã/phường của các tỉnh đang hiện lớp xã, kèm `value` của lớp.
  Map<String, dynamic> buildCommunes() {
    final List<Map<String, dynamic>> features = [];
    for (final String pc in communeProvinces) {
      final CommuneBoundariesModel? geo = _communeGeo[pc];
      if (geo == null) continue;
      final Map<String, LayerValueModel>? values =
          _communeValues['$layerKey:$pc']?.byCode;
      for (final Map<String, dynamic> f in geo.features) {
        final Map<String, dynamic> props = Map<String, dynamic>.of(
          f['properties'] as Map<String, dynamic>? ?? const {},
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
        final Map<String, dynamic>? props = f['properties'] as Map<String, dynamic>?;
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

  /// Tỉnh cần lớp xã: các tỉnh trong khung nhìn khi zoom >= communeMinZoom
  /// (tối đa [maxCommuneProvinces] tỉnh gần tâm nhất), cộng tỉnh đang chọn.
  List<String> _computeCommuneProvinces() {
    final ProvinceBoundariesModel? b = boundaries;
    final List<double>? view = _viewBbox;
    if (b == null) return const [];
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
    for (final String pc in _wantedCommuneProvinces) {
      _loadCommuneGeo(pc);
      _loadCommuneValues(key, pc).then((_) {
        if (_disposed || key != layerKey || !communeProvinces.contains(pc)) return;
        communeVersion++;
        notifyListeners();
      });
    }
  }

  void _refreshShownCommunes() {
    final List<String> shown =
        _wantedCommuneProvinces.where(_communeGeo.containsKey).toList();
    if (shown.join(',') == communeProvinces.join(',')) return;
    communeProvinces = shown;
    communeVersion++;
    choroplethVersion++;
    notifyListeners();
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
      _communeGeo[provinceCode] = await service.getCommuneBoundaries(provinceCode);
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

  /// Giá trị lớp [layer] theo xã của một tỉnh, giữ [refreshInterval]; lỗi thì
  /// thử lại sau 1 phút (như web).
  Future<void> _loadCommuneValues(String layer, String provinceCode) {
    final String key = '$layer:$provinceCode';
    final _LayerCache? hit = _communeValues[key];
    if (hit != null && hit.isFresh(refreshInterval)) return Future.value();
    return _communeValuesPending[key] ??= (() async {
      try {
        final LayerValuesModel res = await service.getLayerWeather(
          layer,
          commune: true,
          province: provinceCode,
        );
        _communeValues[key] = _LayerCache(DateTime.now(), res.byCode);
      } on DioException catch (_) {
        _communeValues[key] = _LayerCache.retrySoon(hit?.byCode, refreshInterval);
      } catch (_) {
        _communeValues[key] = _LayerCache.retrySoon(hit?.byCode, refreshInterval);
      }
    })()
        .whenComplete(() => _communeValuesPending.remove(key));
  }

  Future<void> _ensureCommuneLayers(String provinceCode, List<String> layers) =>
      Future.wait<void>(layers.map((k) => _loadCommuneValues(k, provinceCode)));

  // ---------------------------------------------------------------------------
  // Tìm kiếm (UC2.2)
  // ---------------------------------------------------------------------------

  /// Gợi ý khi gõ: kết quả nội bộ hiện ngay, kết quả đầy đủ (thêm Photon)
  /// thay vào khi có. [lat]/[lon]: tâm bản đồ để ưu tiên kết quả gần.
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
    final Future<void> local = service
        .suggest(q, lat: lat, lon: lon, localOnly: true)
        .then((res) {
      if (token != _searchToken || fullDone || res.items.isEmpty || _disposed) {
        return;
      }
      shownLocal = true;
      suggestions = res.items;
      notifyListeners();
    }).catchError((Object _) {});

    try {
      final SearchResponseModel res = await service.suggest(q, lat: lat, lon: lon);
      fullDone = true;
      if (token != _searchToken || _disposed) return;
      suggestions = res.items;
    } on DioException catch (_) {
      await local;
      if (token != _searchToken || _disposed) return;
      if (!shownLocal) suggestions = const [];
    } catch (_) {
      await local;
      if (token != _searchToken || _disposed) return;
      if (!shownLocal) suggestions = const [];
    }
    searching = false;
    searchCompleted = true;
    notifyListeners();
  }

  /// Tìm đầy đủ (thêm Nominatim) - khi bấm tìm trên bàn phím.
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
      suggestions = const [];
    } catch (_) {
      if (token != _searchToken || _disposed) return;
      suggestions = const [];
    }
    searching = false;
    searchCompleted = true;
    notifyListeners();
  }

  void clearSuggestions() {
    _searchToken++;
    if (suggestions.isEmpty && !searching && !searchCompleted) return;
    suggestions = const [];
    searching = false;
    searchCompleted = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Tải số liệu
  // ---------------------------------------------------------------------------

  Future<void> _loadLayerValues({bool notify = true}) async {
    final String key = layerKey;
    Map<String, LayerValueModel> values = const {};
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
    if (notify) notifyListeners();
  }

  void _startRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(refreshInterval, (_) => _refresh());
  }

  Future<void> _refresh() async {
    final AllWeatherModel? all = await _safe(service.getAllWeather);
    if (_disposed) return;
    if (all != null) allWeather = all;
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
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _refreshTimer?.cancel();
    super.dispose();
  }
}

/// Giá trị một lớp theo xã của một tỉnh, kèm thời điểm tải.
class _LayerCache {
  final DateTime at;
  final Map<String, LayerValueModel> byCode;

  const _LayerCache(this.at, this.byCode);

  /// Lỗi tải: giữ số liệu cũ (nếu có) và cho phép thử lại sau 1 phút.
  factory _LayerCache.retrySoon(Map<String, LayerValueModel>? previous, Duration ttl) {
    return _LayerCache(
      DateTime.now().subtract(ttl).add(const Duration(minutes: 1)),
      previous ?? const {},
    );
  }

  bool isFresh(Duration ttl) => DateTime.now().difference(at) < ttl;
}
