import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:math' show Point, min;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../repository/weather_map_repositories.dart';
import '../model/map_config_model.dart';
import '../model/map_advisory_model.dart';
import '../model/map_place_model.dart';
import '../model/map_selection_model.dart';
import '../model/map_simulation_model.dart';
import '../model/map_weather_model.dart';
import 'map_callout_widget.dart';
import 'map_detail_sheet_widget.dart';
import 'map_layer_popup_widget.dart';
import 'map_legend_widget.dart';
import 'map_zoom_control_widget.dart';
import 'map_round_button.dart';
import 'map_advisory_sheet_widget.dart';
import 'map_search_bar_widget.dart';
import 'map_simulation_actions_widget.dart';
import 'map_simulation_editor_sheet.dart';
import 'map_sovereignty_label_widget.dart';
import 'map_timeline_widget.dart';
import 'map_suggestion_list_widget.dart';

class WeatherMapViewWidget extends StatefulWidget {
  const WeatherMapViewWidget({super.key});

  @override
  State<WeatherMapViewWidget> createState() => _WeatherMapViewWidgetState();
}

class _WeatherMapViewWidgetState extends State<WeatherMapViewWidget> {
  static const String _sourceId = 'wf-provinces';
  static const String _fillLayerId = 'wf-province-fill';
  static const String _lineLayerId = 'wf-province-line';
  static const String _selectedLayerId = 'wf-province-selected';
  static const String _communeSourceId = 'wf-communes';
  static const String _communeFillLayerId = 'wf-commune-fill';
  static const String _communeLineLayerId = 'wf-commune-line';
  static const String _communeSelectedLayerId = 'wf-commune-selected';
  static const Duration _searchDelay = Duration(milliseconds: 300);
  static const Duration _flyDuration = Duration(milliseconds: 900);

  static final RegExp _labelLayer =
      RegExp(r'(label|name|place|poi|housenumber|shield)');

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _searchDebounce;

  MapLibreMapController? _controller;
  bool _styleReady = false;
  int _appliedVersion = -1;
  int _appliedCommuneVersion = -1;
  int _appliedColorVersion = -1;
  String? _appliedOutlineKey;
  String? _appliedLayerKey;
  int? _appliedSelectionToken;
  int? _flownSelectionToken;

  /// Vị trí callout + nhãn chủ quyền trên màn hình. Đổi theo từng khung hình khi
  /// kéo bản đồ nên tách riêng: chỉ lớp phủ build lại, không build lại cả màn
  /// (kể cả MapLibreMap).
  final ValueNotifier<_MapOverlay> _overlay =
      ValueNotifier<_MapOverlay>(_MapOverlay.empty);
  static const _advisorySourceId = 'wf-advisories';
  static const _advisoryLayerId = 'wf-advisories-symbols';
  final Set<String> _advisoryImages = {};
  bool _advisoryLayerReady = false;
  bool _syncingAdvisories = false, _advisorySyncAgain = false;
  MapAdvisoriesModel? _projectedAdvisories;
  bool? _projectedTodayOnly, _projectedDangerOnly;
  bool _projecting = false;
  bool _projectAgain = false;

  bool _layerPanelOpen = false;
  bool _locating = false;
  bool _noticeScheduled = false;

  CameraPosition? _initialCamera;
  Size? _mapSize;

  final Map<String, String> _appliedColors = {};
  WeatherMapRepositories? _repo;

  @override
  void initState() {
    super.initState();
    MapLibreMap.useHybridComposition = true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final WeatherMapRepositories repo = context.read<WeatherMapRepositories>();
    if (identical(repo, _repo)) return;
    _repo?.removeListener(_onRepoChanged);
    _repo = repo..addListener(_onRepoChanged);
  }

  void _onRepoChanged() {
    final WeatherMapRepositories? repo = _repo;
    if (repo != null &&
        _styleReady &&
        (!identical(_projectedAdvisories, repo.advisories) ||
            _projectedTodayOnly != repo.advisoryTodayOnly ||
            _projectedDangerOnly != repo.advisoryDangerOnly)) {
      _projectedAdvisories = repo.advisories;
      _projectedTodayOnly = repo.advisoryTodayOnly;
      _projectedDangerOnly = repo.advisoryDangerOnly;
      unawaited(_syncNativeAdvisories());
    }
    if (repo == null ||
        !_styleReady ||
        repo.colorVersion == _appliedColorVersion) return;
    _runSync();
  }

  @override
  void dispose() {
    _repo?.removeListener(_onRepoChanged);
    _searchDebounce?.cancel();
    _controller?.removeListener(_onCameraChanged);
    _searchController.dispose();
    _searchFocus.dispose();
    _overlay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final MapLayerModel layer =
        context.select((WeatherMapRepositories p) => p.layer);
    final List<MapLayerModel> layers =
        context.select((WeatherMapRepositories p) => p.layers);
    final int version =
        context.select((WeatherMapRepositories p) => p.choroplethVersion);
    final int communeVersion =
        context.select((WeatherMapRepositories p) => p.communeVersion);
    final MapSelectionModel? selection =
        context.select((WeatherMapRepositories p) => p.selection);
    final String? notice =
        context.select((WeatherMapRepositories p) => p.notice);
    final List<DateTime> times =
        context.select((WeatherMapRepositories p) => p.timeline);
    final int timeIndex =
        context.select((WeatherMapRepositories p) => p.timeIndex);
    final bool hasTimeline = times.length > 1;
    final MapSimulationModel? simulation =
        context.select((WeatherMapRepositories p) => p.simulation);
    final SimulationPhase simPhase =
        context.select((WeatherMapRepositories p) => p.simPhase);
    final SimulationHourModel? simHour =
        context.select((WeatherMapRepositories p) => p.simHour);
    final bool simLayerSupported =
        context.select((WeatherMapRepositories p) => p.simLayerSupported);
    final bool canSimulate =
        context.select((WeatherMapRepositories p) => p.canSimulate);

    _scheduleSync(version, communeVersion, layer.key, selection);
    if (notice != null) _scheduleNotice(notice);

    final double top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned.fill(child: _buildMap()),
        Positioned.fill(
          child: ValueListenableBuilder<_MapOverlay>(
            valueListenable: _overlay,
            builder: (_, overlay, __) => Stack(
              clipBehavior: Clip.none,
              children: [
                for (final l in overlay.labels)
                  _buildSovereigntyLabel(l.label, l.at),
                if (selection != null && overlay.anchor != null)
                  _buildCallout(selection, overlay.anchor!),
              ],
            ),
          ),
        ),
        Positioned(
            top: top + 112, left: 14, child: MapLegendWidget(layer: layer)),
        Positioned(top: top + 65, right: 16, child: _buildSideButtons()),
        if (_layerPanelOpen)
          Positioned(
            top: top + 165,
            right: 71,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: (MediaQuery.sizeOf(context).height - top - 210)
                      .clamp(80.0, 520.0)),
              child: MapLayerPopupWidget(
                layers: layers,
                selectedKey: layer.key,
                onSelect: _onSelectLayer,
              ),
            ),
          ),
        Positioned(top: top + 11, left: 16, right: 16, child: _buildTopBar()),
        Positioned(
            top: top + 63, left: 68, right: 16, child: _buildSuggestions()),
        if (selection == null && hasTimeline && simulation == null)
          Positioned(
            left: 16,
            right: 16,
            bottom: _bottomGap(),
            child: _TimelineHost(layerLabel: layer.label),
          ),
        if (selection != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: MapDetailSheetWidget(
              selection: selection,
              forecastAt: timeIndex > 0 && hasTimeline && simulation == null
                  ? times[timeIndex]
                  : null,
              timeline: simHour != null
                  ? const _SimulationTimelineHost()
                  : hasTimeline && simulation == null
                      ? const _TimelineHost()
                      : null,
              simulation: simulation,
              simPhase: simPhase,
              specOf: context.read<WeatherMapRepositories>().specOf,
              simHour: simHour,
              simNote: simHour != null && !simLayerSupported
                  ? LocaleKeys.mapSimLayerUnsupported
                  : null,
              onEditParam: (p) => _onEditSimulationParam(p),
              onResetSimulation:
                  context.read<WeatherMapRepositories>().resetSimulation,
              footer: canSimulate && selection.provinceCode != null
                  ? const MapSimulationActionsWidget()
                  : null,
              onClose: () {
                final WeatherMapRepositories repo =
                    context.read<WeatherMapRepositories>();
                repo.cancelSimulation();
                repo.clearSelection();
              },
            ),
          ),
      ],
    );
  }

  double _bottomGap() {
    final double inset = MediaQuery.paddingOf(context).bottom;
    return inset > 17 ? inset : 17;
  }

  EdgeInsets _vietnamPadding() {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return EdgeInsets.fromLTRB(56, safe.top + 76, 64, safe.bottom + 150);
  }

  CameraPosition _vietnamCameraFor(Size size, MapViewModel view) {
    final ({double lat, double lon, double zoom}) cam = vietnamCamera(
      size,
      _vietnamPadding(),
      maxZoom: view.maxZoom,
    );
    return CameraPosition(target: LatLng(cam.lat, cam.lon), zoom: cam.zoom);
  }

  Widget _buildMap() {
    final MapViewModel view =
        context.select((WeatherMapRepositories p) => p.config.view);
    final String? styleUrl =
        context.select((WeatherMapRepositories p) => p.styleUrl);
    final List<double> b = view.maxBounds;
    return LayoutBuilder(
      builder: (context, constraints) {
        _mapSize = constraints.biggest;
        _initialCamera ??= _vietnamCameraFor(_mapSize!, view);
        return _buildMapLibre(view, styleUrl, b);
      },
    );
  }

  Widget _buildMapLibre(MapViewModel view, String? styleUrl, List<double> b) {
    return MapLibreMap(
      styleString: styleUrl ?? fallbackMapStyle(),
      initialCameraPosition: _initialCamera!,
      minMaxZoomPreference: MinMaxZoomPreference(
        min(view.minZoom, _initialCamera!.zoom),
        view.maxZoom,
      ),
      cameraTargetBounds: CameraTargetBounds(
        LatLngBounds(
            southwest: LatLng(b[0], b[1]), northeast: LatLng(b[2], b[3])),
      ),
      trackCameraPosition: true,
      compassEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      myLocationEnabled: false,
      attributionButtonPosition: AttributionButtonPosition.bottomRight,
      attributionButtonMargins: const Point(-200, -200),
      attributionButtonColor: Colors.transparent,
      onMapCreated: _onMapCreated,
      onStyleLoadedCallback: _onStyleLoaded,
      onMapClick: _onMapClick,
      onCameraIdle: _onCameraIdle,
    );
  }

  void _onMapCreated(MapLibreMapController controller) {
    _controller?.removeListener(_onCameraChanged);
    _controller = controller..addListener(_onCameraChanged);
  }

  Future<void> _onStyleLoaded() async {
    final MapLibreMapController? c = _controller;
    if (c == null || !mounted) return;
    final WeatherMapRepositories provider =
        context.read<WeatherMapRepositories>();
    _styleReady = false;
    _advisoryLayerReady = false;
    _advisoryImages.clear();
    _appliedColors.clear();

    String? belowLayerId;
    try {
      final List<dynamic> ids = await c.getLayerIds();
      belowLayerId = ids
          .map((e) => '$e')
          .where((id) => _labelLayer.hasMatch(id))
          .firstOrNull;
    } catch (_) {
      belowLayerId = null;
    }

    try {
      await c.addGeoJsonSource(_sourceId, provider.buildChoropleth());
      await c.addFillLayer(
        _sourceId,
        _fillLayerId,
        FillLayerProperties(
          fillColor: layerFillColorExpression(provider.layer),
          fillOpacity: provinceFillOpacityExpression(
              hasBasemap: provider.hasBasemap,
              covered: provider.communeProvinces),
        ),
        belowLayerId: belowLayerId,
        enableInteraction: false,
      );
      await c.addLineLayer(
        _sourceId,
        _lineLayerId,
        LineLayerProperties(
          lineColor: colorToHex(ColorApp.mapProvinceLine),
          lineOpacity: 0.85,
          lineWidth: const [
            'interpolate',
            ['linear'],
            ['zoom'],
            5,
            0.6,
            8,
            1.4,
          ],
        ),
        belowLayerId: belowLayerId,
        enableInteraction: false,
      );
      await c.addGeoJsonSource(_communeSourceId, provider.buildCommunes());
      await c.addFillLayer(
        _communeSourceId,
        _communeFillLayerId,
        FillLayerProperties(
          fillColor: layerFillColorExpression(provider.layer),
          fillOpacity: communeFillOpacityExpression(),
        ),
        belowLayerId: belowLayerId,
        enableInteraction: false,
      );
      await c.addLineLayer(
        _communeSourceId,
        _communeLineLayerId,
        LineLayerProperties(
          lineColor: colorToHex(ColorApp.mapProvinceLine),
          lineOpacity: 0.7,
          lineWidth: const [
            'interpolate',
            ['linear'],
            ['zoom'],
            9,
            0.5,
            12,
            0.8,
          ],
        ),
        belowLayerId: belowLayerId,
        enableInteraction: false,
      );
      await c.addLineLayer(
        _sourceId,
        _selectedLayerId,
        LineLayerProperties(
          lineColor: colorToHex(ColorApp.mapProvinceSelected),
          lineWidth: 2.6,
        ),
        filter: _provinceOutlineFilter(provider.selection),
        enableInteraction: false,
      );
      await c.addLineLayer(
        _communeSourceId,
        _communeSelectedLayerId,
        LineLayerProperties(
          lineColor: colorToHex(ColorApp.mapProvinceSelected),
          lineWidth: 2.2,
        ),
        filter: _communeOutlineFilter(provider.selection),
        enableInteraction: false,
      );
    } catch (_) {
      await c.setGeoJsonSource(_sourceId, provider.buildChoropleth());
      await c.setGeoJsonSource(_communeSourceId, provider.buildCommunes());
    }
    await c.addGeoJsonSource(
        _advisorySourceId, const {'type': 'FeatureCollection', 'features': []});
    await c.addSymbolLayer(
        _advisorySourceId,
        _advisoryLayerId,
        const SymbolLayerProperties(
            iconImage: ['get', 'icon'],
            iconSize: 1,
            iconAnchor: 'bottom-left',
            iconOffset: [6, -6],
            iconAllowOverlap: true,
            iconIgnorePlacement: true),
        maxzoom: provider.config.communeMinZoom,
        enableInteraction: false);
    _advisoryLayerReady = true;
    if (!mounted) return;
    _styleReady = true;
    await _syncNativeAdvisories();
    _appliedVersion = provider.choroplethVersion;
    _appliedCommuneVersion = provider.communeVersion;
    _appliedColorVersion = provider.colorVersion;
    if (provider.hourProvinceValues != null) await _applyColors(c, provider);
    _appliedOutlineKey = _outlineKey(provider.selection);
    _appliedLayerKey = provider.layerKey;
    _appliedSelectionToken = provider.selection?.token;

    final Size? size = _mapSize;
    if (size != null && provider.selection == null) {
      await c.moveCamera(
        CameraUpdate.newCameraPosition(
            _vietnamCameraFor(size, provider.config.view)),
      );
    }
    await _onCameraIdle();
    _project();
    await _focusUserRegion();
  }

  Future<void> _focusUserRegion() async {
    final MapLibreMapController? c = _controller;
    final Size? size = _mapSize;
    if (c == null || size == null || !mounted) return;
    final WeatherMapRepositories provider =
        context.read<WeatherMapRepositories>();
    final CameraPosition? before = c.cameraPosition;
    final List<double>? region = await provider.regionBoundsAtCurrentLocation();
    if (region == null || !mounted || provider.selection != null) return;
    final CameraPosition? now = c.cameraPosition;
    if (before != null && now != null && _cameraMoved(before, now)) return;

    final ({double lat, double lon, double zoom}) cam = fitBoundsCamera(
      region,
      size,
      _vietnamPadding(),
      maxZoom: provider.config.view.maxZoom,
    );
    await c.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(cam.lat, cam.lon), zoom: cam.zoom),
      ),
      duration: _flyDuration,
    );
  }

  static bool _cameraMoved(CameraPosition a, CameraPosition b) =>
      (a.zoom - b.zoom).abs() > 0.05 ||
      (a.target.latitude - b.target.latitude).abs() > 0.01 ||
      (a.target.longitude - b.target.longitude).abs() > 0.01;

  List<Object> _provinceOutlineFilter(MapSelectionModel? selection) {
    final String code = selection?.kind == MapSelectionKind.province
        ? (selection?.provinceCode ?? '')
        : '';
    return [
      '==',
      ['get', 'code'],
      code,
    ];
  }

  List<Object> _communeOutlineFilter(MapSelectionModel? selection) {
    return [
      '==',
      ['get', 'code'],
      selection?.communeCode ?? '',
    ];
  }

  String _outlineKey(MapSelectionModel? s) =>
      '${s?.kind.name}|${s?.provinceCode}|${s?.communeCode}';

  void _scheduleSync(
    int version,
    int communeVersion,
    String layerKey,
    MapSelectionModel? selection,
  ) {
    if (!_styleReady) return;
    final bool selectionChanged = selection?.token != _appliedSelectionToken ||
        _outlineKey(selection) != _appliedOutlineKey;
    if (version == _appliedVersion &&
        communeVersion == _appliedCommuneVersion &&
        layerKey == _appliedLayerKey &&
        !selectionChanged) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _runSync());
  }

  bool _syncing = false;
  bool _syncAgain = false;

  Future<void> _runSync() async {
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _syncAgain = false;
        await _sync();
      } while (_syncAgain && mounted);
    } finally {
      _syncing = false;
    }
  }

  Future<void> _onCameraIdle() async {
    final MapLibreMapController? c = _controller;
    if (c == null || !mounted || !_styleReady) return;
    try {
      final LatLngBounds region = await c.getVisibleRegion();
      final double zoom = c.cameraPosition?.zoom ?? 0;
      if (!mounted) return;
      context.read<WeatherMapRepositories>().updateViewport(
        zoom: zoom,
        bbox: [
          region.southwest.longitude,
          region.southwest.latitude,
          region.northeast.longitude,
          region.northeast.latitude,
        ],
      );
    } catch (_) {
      // Bản đồ đang huỷ: bỏ qua.
    }
  }

  Future<void> _applyColors(
      MapLibreMapController c, WeatherMapRepositories provider) async {
    final Map<String, double>? provinces = provider.hourProvinceValues;
    final Map<String, double>? communes = provider.hourCommuneValues;
    final String? simRegion = provider.simOverlayRegion;
    await _setFill(
      c,
      _fillLayerId,
      provinces == null
          ? layerFillColorExpression(provider.layer)
          : hourFillColorExpression(provider.layer, provinces),
      simRegion != null
          ? simulationFillOpacityExpression(simRegion)
          : provinceFillOpacityExpression(
              hasBasemap: provider.hasBasemap,
              covered: provider.communeProvinces),
    );
    await _setFill(
      c,
      _communeFillLayerId,
      communes == null
          ? layerFillColorExpression(provider.layer)
          : hourFillColorExpression(provider.layer, communes),
      communeFillOpacityExpression(),
    );
  }

  Future<void> _setFill(
    MapLibreMapController c,
    String layerId,
    Object color,
    Object opacity,
  ) async {
    final String key = jsonEncode([color, opacity]);
    if (_appliedColors[layerId] == key) return;
    _appliedColors[layerId] = key;
    await c.setLayerProperties(
      layerId,
      FillLayerProperties(fillColor: color, fillOpacity: opacity),
    );
  }

  Future<void> _sync() async {
    final MapLibreMapController? c = _controller;
    if (c == null || !mounted || !_styleReady) return;
    final WeatherMapRepositories provider =
        context.read<WeatherMapRepositories>();

    if (provider.layerKey != _appliedLayerKey) {
      _appliedLayerKey = provider.layerKey;
      _appliedColors.clear();
    }
    if (provider.colorVersion != _appliedColorVersion ||
        _appliedColors.isEmpty) {
      _appliedColorVersion = provider.colorVersion;
      await _applyColors(c, provider);
    }
    if (provider.choroplethVersion != _appliedVersion) {
      _appliedVersion = provider.choroplethVersion;
      await c.setGeoJsonSource(_sourceId, provider.buildChoropleth());
    }
    if (provider.communeVersion != _appliedCommuneVersion) {
      _appliedCommuneVersion = provider.communeVersion;
      await c.setGeoJsonSource(_communeSourceId, provider.buildCommunes());
    }
    final MapSelectionModel? selection = provider.selection;
    final String outlineKey = _outlineKey(selection);
    if (outlineKey != _appliedOutlineKey) {
      _appliedOutlineKey = outlineKey;
      await c.setFilter(_selectedLayerId, _provinceOutlineFilter(selection));
      await c.setFilter(
          _communeSelectedLayerId, _communeOutlineFilter(selection));
    }
    if (selection?.token != _appliedSelectionToken) {
      _appliedSelectionToken = selection?.token;
      if (selection != null &&
          selection.kind == MapSelectionKind.location &&
          selection.token != _flownSelectionToken) {
        _flownSelectionToken = selection.token;
        await c.animateCamera(
          CameraUpdate.newLatLngZoom(LatLng(selection.lat, selection.lon), 13),
          duration: _flyDuration,
        );
      }
      _project();
    }
  }

  Future<void> _onMapClick(Point<double> point, LatLng latLng) async {
    final WeatherMapRepositories provider =
        context.read<WeatherMapRepositories>();
    _searchFocus.unfocus();
    provider.clearSuggestions();
    if (_layerPanelOpen) {
      setState(() => _layerPanelOpen = false);
      return;
    }
    final MapLibreMapController? c = _controller;
    if (c == null || !_styleReady) return;
    final badgeCode = await _codeAt(c, point, _advisoryLayerId);
    if (!mounted) return;
    if (badgeCode != null) {
      await _selectAdvisoryProvince(badgeCode);
      return;
    }
    final SovereigntyZone? zone =
        sovereigntyZoneAt(latLng.latitude, latLng.longitude);
    if (zone != null) {
      provider.selectZone(zone, latLng.latitude, latLng.longitude);
      return;
    }
    final String? communeCode = await _codeAt(c, point, _communeFillLayerId);
    if (!mounted) return;
    if (communeCode != null) {
      provider.selectCommune(communeCode, latLng.latitude, latLng.longitude);
      return;
    }
    final String? code = await _codeAt(c, point, _fillLayerId);
    if (!mounted) return;
    if (code != null) {
      provider.selectProvince(code, latLng.latitude, latLng.longitude);
    } else {
      provider.clearSelection();
    }
  }

  Future<String?> _codeAt(
    MapLibreMapController c,
    Point<double> point,
    String layerId,
  ) async {
    try {
      final List<dynamic> features =
          await c.queryRenderedFeatures(point, [layerId], null);
      return features.map(_featureCode).whereType<String>().firstOrNull;
    } catch (_) {
      return null;
    }
  }

  static String? _featureCode(dynamic feature) {
    final dynamic f = feature is String ? _tryDecode(feature) : feature;
    if (f is! Map) return null;
    final dynamic props = f['properties'];
    return props is Map ? props['code'] as String? : null;
  }

  static dynamic _tryDecode(String raw) {
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  void _onCameraChanged() => _project();

  Future<void> _project() async {
    final MapLibreMapController? c = _controller;
    if (c == null || !mounted) return;
    if (_projecting) {
      _projectAgain = true;
      return;
    }
    _projecting = true;
    try {
      final WeatherMapRepositories provider =
          context.read<WeatherMapRepositories>();
      final MapSelectionModel? selection = provider.selection;
      final double zoom = c.cameraPosition?.zoom ?? 0;
      final List<SovereigntyLabelModel> labels = [
        for (final SovereigntyLabelModel l in provider.config.sovereigntyLabels)
          if (zoom >= l.minZoom) l,
      ];
      // Không có gì cần đặt: khỏi gọi sang native và khỏi build lại.
      if (selection == null && labels.isEmpty) {
        _overlay.value = _MapOverlay.empty;
        return;
      }
      final List<Point<num>> points = await Future.wait([
        if (selection != null)
          c.toScreenLocation(LatLng(selection.lat, selection.lon)),
        for (final SovereigntyLabelModel l in labels)
          c.toScreenLocation(LatLng(l.lat, l.lon)),
      ]);
      if (!mounted) return;
      final double ratio =
          Platform.isAndroid ? MediaQuery.devicePixelRatioOf(context) : 1;
      Offset toOffset(Point<num> pt) => Offset(pt.x / ratio, pt.y / ratio);
      int i = 0;
      final Offset? anchor = selection != null ? toOffset(points[i++]) : null;
      final List<({SovereigntyLabelModel label, Offset at})> placed = [
        for (final SovereigntyLabelModel l in labels)
          (label: l, at: toOffset(points[i++])),
      ];
      final _MapOverlay next = _MapOverlay(anchor, placed);
      if (next != _overlay.value) _overlay.value = next;
    } catch (_) {
      // Bản đồ đang huỷ: bỏ qua.
    } finally {
      _projecting = false;
      if (_projectAgain) {
        _projectAgain = false;
        _project();
      }
    }
  }

  Future<void> _syncNativeAdvisories() async {
    final c = _controller;
    if (c == null || !mounted || !_advisoryLayerReady) return;
    if (_syncingAdvisories) {
      _advisorySyncAgain = true;
      return;
    }
    _syncingAdvisories = true;
    try {
      final repo = context.read<WeatherMapRepositories>();
      for (final items in repo.advisoryGroups.values) {
        final item = items.first;
        if (item.rank < 2) continue;
        final key = 'advisory-${item.type}-${item.level}';
        if (_advisoryImages.contains(key)) continue;
        final bytes = await mapAdvisoryMarkerImage(
            MapWebIcons.advisoriesByType[item.type] ?? MapWebIcons.warning,
            danger: item.level == 'DANGER',
            pixelRatio: MediaQuery.devicePixelRatioOf(context));
        if (!mounted || !identical(c, _controller) || !_advisoryLayerReady)
          return;
        await c.addImage(key, bytes);
        _advisoryImages.add(key);
      }
      if (!mounted || !identical(c, _controller) || !_advisoryLayerReady)
        return;
      await c.setGeoJsonSource(_advisorySourceId, repo.buildAdvisoryGeoJson());
    } catch (_) {
      // Style bị thay/hủy trong lúc nạp icon: đồng bộ lại khi style kế tiếp sẵn sàng.
    } finally {
      _syncingAdvisories = false;
      if (_advisorySyncAgain) {
        _advisorySyncAgain = false;
        unawaited(_syncNativeAdvisories());
      }
    }
  }

  Future<void> _selectAdvisoryProvince(String code) async {
    final repo = context.read<WeatherMapRepositories>();
    final province = repo.boundaries?.byCode[code];
    if (province?.centroidLat == null || province?.centroidLon == null) return;
    repo.selectProvince(code, province!.centroidLat!, province.centroidLon!);
    final c = _controller;
    if (c == null) return;
    await _runSync();
    if (!mounted) return;
    final box = province.bbox;
    if (box != null) {
      await c.animateCamera(
          CameraUpdate.newLatLngBounds(
              LatLngBounds(
                  southwest: LatLng(box[1], box[0]),
                  northeast: LatLng(box[3], box[2])),
              left: 48,
              top: 130,
              right: 48,
              bottom: 320),
          duration: _flyDuration);
    } else {
      await c.animateCamera(
          CameraUpdate.newLatLngZoom(
              LatLng(province.centroidLat!, province.centroidLon!), 7),
          duration: _flyDuration);
    }
    _project();
  }

  Future<void> _onEditSimulationParam(SimulationParam param) async {
    final WeatherMapRepositories repo = context.read<WeatherMapRepositories>();
    final MapSimulationModel? sim = repo.simulation;
    if (sim == null) return;
    final double? picked = await showMapSimulationEditor(
      context,
      placeName: sim.placeName,
      param: param,
      spec: repo.specOf(param),
      base: param.baseOf(sim.base),
      adjust: sim.adjustOf(param),
    );
    if (picked == null || !mounted) return;
    repo.setSimulationAdjust(param, picked);
  }

  Widget _buildSovereigntyLabel(SovereigntyLabelModel label, Offset at) {
    return Positioned(
      left: at.dx,
      top: at.dy,
      child: IgnorePointer(
        child: FractionalTranslation(
          translation: const Offset(-0.5, -0.5),
          child: MapSovereigntyLabelWidget(label: label),
        ),
      ),
    );
  }

  String? _calloutTime() {
    final WeatherMapRepositories repo = context.read<WeatherMapRepositories>();
    final DateTime? at = repo.forecastAt;
    return at == null ? null : formatHour(at);
  }

  Widget _buildCallout(MapSelectionModel selection, Offset anchor) {
    return Positioned(
      left: anchor.dx,
      top: anchor.dy,
      child: IgnorePointer(
        child: FractionalTranslation(
          translation: const Offset(-0.5, -1),
          child:
              MapCalloutWidget(selection: selection, timeLabel: _calloutTime()),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        MapRoundButton(
          icon: Icons.chevron_left,
          iconColor: ColorApp.mapTextPrimary,
          iconSize: 22,
          onTap: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: MapSearchBarWidget(
            controller: _searchController,
            focusNode: _searchFocus,
            onChanged: _onSearchChanged,
            onSubmitted: (q) {
              _searchDebounce?.cancel();
              context.read<WeatherMapRepositories>().search(q);
            },
            onClear: () {
              _searchDebounce?.cancel();
              _searchController.clear();
              context.read<WeatherMapRepositories>().clearSuggestions();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestions() {
    final List<SearchItemModel> items =
        context.select((WeatherMapRepositories p) => p.suggestions);
    final bool searching =
        context.select((WeatherMapRepositories p) => p.searching);
    final bool completed =
        context.select((WeatherMapRepositories p) => p.searchCompleted);
    return MapSuggestionListWidget(
      items: items,
      searching: searching,
      completed: completed,
      onPick: _onPickSearchResult,
    );
  }

  Future<void> _openAdvisories() async {
    setState(() => _layerPanelOpen = false);
    final repo = context.read<WeatherMapRepositories>();
    repo.pause();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorApp.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => ChangeNotifierProvider.value(
          value: repo, child: const MapAdvisorySheetWidget()),
    );
  }

  Widget _buildSideButtons() {
    return Column(
      children: [
        Stack(clipBehavior: Clip.none, children: [
          MapRoundButton(
              icon: Icons.warning_amber_rounded,
              iconWidget: const MapWebIcon(MapWebIcons.warning,
                  size: 20, color: ColorApp.mapAlertDanger),
              iconColor: ColorApp.mapAlertDanger,
              onTap: _openAdvisories),
          Positioned(
              right: 0,
              top: -3,
              child: Selector<WeatherMapRepositories, int>(
                selector: (_, p) => p.advisories.items.length,
                builder: (_, count, __) => count == 0
                    ? const SizedBox.shrink()
                    : Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                            color: ColorApp.mapAlertDanger,
                            shape: BoxShape.circle),
                        child: Text('$count', style: OneUiText.mapAlertBadge),
                      ),
              )),
        ]),
        const SizedBox(height: 12),
        MapRoundButton(
          icon: Icons.navigation_outlined,
          iconColor: ColorApp.mapAccent,
          busy: _locating,
          onTap: _onLocate,
        ),
        const SizedBox(height: 12),
        MapRoundButton(
          icon: Icons.layers_outlined,
          iconColor: ColorApp.mapTextPrimary,
          onTap: () => setState(() => _layerPanelOpen = !_layerPanelOpen),
        ),
        const SizedBox(height: 12),
        MapZoomControlWidget(
          onZoomIn: () => _zoom(CameraUpdate.zoomIn()),
          onZoomOut: () => _zoom(CameraUpdate.zoomOut()),
        ),
      ],
    );
  }

  Future<void> _zoom(CameraUpdate update) async {
    if (_layerPanelOpen) setState(() => _layerPanelOpen = false);
    await _controller?.animateCamera(update,
        duration: const Duration(milliseconds: 250));
  }

  void _onSelectLayer(String key) {
    setState(() => _layerPanelOpen = false);
    context.read<WeatherMapRepositories>().selectLayer(key);
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDelay, () {
      if (!mounted) return;
      final LatLng? center = _controller?.cameraPosition?.target;
      context.read<WeatherMapRepositories>().suggest(
            query,
            lat: center?.latitude,
            lon: center?.longitude,
          );
    });
  }

  Future<void> _onPickSearchResult(SearchItemModel item) async {
    _searchDebounce?.cancel();
    _searchFocus.unfocus();
    _searchController.text = item.name;
    final WeatherMapRepositories provider =
        context.read<WeatherMapRepositories>();
    final Future<void> pick = provider.pickSearchResult(item);
    _flownSelectionToken = provider.selection?.token;

    final MapLibreMapController? c = _controller;
    final List<double>? bbox = item.bbox;
    if (c != null) {
      if (item.isArea && bbox != null) {
        await c.animateCamera(
          CameraUpdate.newLatLngBounds(
            LatLngBounds(
              southwest: LatLng(bbox[1], bbox[0]),
              northeast: LatLng(bbox[3], bbox[2]),
            ),
            left: 48,
            top: 160,
            right: 48,
            bottom: 340,
          ),
          duration: _flyDuration,
        );
      } else {
        await c.animateCamera(
          CameraUpdate.newLatLngZoom(LatLng(item.lat, item.lon), 14),
          duration: _flyDuration,
        );
      }
    }
    await pick;
  }

  Future<void> _onLocate() async {
    setState(() {
      _locating = true;
      _layerPanelOpen = false;
    });
    await context.read<WeatherMapRepositories>().locate();
    if (!mounted) return;
    setState(() => _locating = false);
  }

  void _scheduleNotice(String notice) {
    if (_noticeScheduled) return;
    _noticeScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _noticeScheduled = false;
      if (!mounted) return;
      context.read<WeatherMapRepositories>().consumeNotice();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(notice, style: OneUiText.toast)),
      );
    });
  }
}

const List<double> kVietnamMainlandBounds = [8.4, 102.1, 23.4, 109.5];

({double lat, double lon, double zoom}) vietnamCamera(
  Size size,
  EdgeInsets padding, {
  double minZoom = 0,
  double maxZoom = 22,
}) =>
    fitBoundsCamera(
      kVietnamMainlandBounds,
      size,
      padding,
      minZoom: minZoom,
      maxZoom: maxZoom,
    );

({double lat, double lon, double zoom}) fitBoundsCamera(
  List<double> bounds,
  Size size,
  EdgeInsets padding, {
  double minZoom = 0,
  double maxZoom = 22,
}) {
  double mercX(double lon) => (lon + 180) / 360;
  double mercY(double lat) {
    final double phi = lat * math.pi / 180;
    return (1 - math.log(math.tan(math.pi / 4 + phi / 2)) / math.pi) / 2;
  }

  final List<double> b = bounds; // [south, west, north, east]
  final double xW = mercX(b[1]);
  final double xE = mercX(b[3]);
  final double yN = mercY(b[2]);
  final double yS = mercY(b[0]);
  final double availW = math.max(1, size.width - padding.horizontal);
  final double availH = math.max(1, size.height - padding.vertical);

  final double world = math.min(availW / (xE - xW), availH / (yS - yN));
  final double zoom =
      (math.log(world / 512) / math.ln2).clamp(minZoom, maxZoom).toDouble();
  final double worldAtZoom = 512 * math.pow(2, zoom).toDouble();

  final double cx =
      (xW + xE) / 2 - (padding.left - padding.right) / 2 / worldAtZoom;
  final double cy =
      (yN + yS) / 2 - (padding.top - padding.bottom) / 2 / worldAtZoom;
  final double lon = cx * 360 - 180;
  final double n = math.pi * (1 - 2 * cy);
  final double lat =
      math.atan((math.exp(n) - math.exp(-n)) / 2) * 180 / math.pi;
  return (lat: lat, lon: lon, zoom: zoom);
}

String colorToHex(Color color) {
  final int argb = color.toARGB32();
  return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}

String fallbackMapStyle() {
  final String bg = colorToHex(ColorApp.mapFallbackBackground);
  return '{"version":8,"sources":{},"layers":[{"id":"background",'
      '"type":"background","paint":{"background-color":"$bg"}}]}';
}

List<Object> layerFillColorExpression(MapLayerModel layer) {
  return [
    'case',
    ['has', 'value'],
    [
      'interpolate',
      ['linear'],
      ['get', 'value'],
      for (final MapColorStop s in layer.stops) ...[s.value, s.hex],
    ],
    colorToHex(ColorApp.mapNoData),
  ];
}

Object hourFillColorExpression(
    MapLayerModel layer, Map<String, double> values) {
  final String noData = colorToHex(ColorApp.mapNoData);
  if (values.isEmpty) return noData;
  const double missing = -99999;
  return [
    'let',
    'v',
    [
      'match',
      ['get', 'code'],
      for (final MapEntry<String, double> e in values.entries) ...[
        e.key,
        e.value
      ],
      missing,
    ],
    [
      'case',
      [
        '==',
        ['var', 'v'],
        missing
      ],
      noData,
      [
        'interpolate',
        ['linear'],
        ['var', 'v'],
        for (final MapColorStop s in layer.stops) ...[s.value, s.hex],
      ],
    ],
  ];
}

/// [covered]: tỉnh đang hiện lớp phường / xã, tô gần trong suốt để lộ lớp xã.
List<Object> provinceFillOpacityExpression({
  required bool hasBasemap,
  List<String> covered = const [],
}) {
  List<Object> withValue(double opacity) => [
        'case',
        if (covered.isNotEmpty) ...[
          [
            'in',
            ['get', 'code'],
            ['literal', covered]
          ],
          0.03,
        ],
        ['has', 'value'],
        opacity,
        opacity < 0.2 ? opacity : 0.2,
      ];
  if (!hasBasemap) {
    return [
      'step',
      ['zoom'],
      withValue(0.82),
      8,
      withValue(0.6)
    ];
  }
  return [
    'step',
    ['zoom'],
    withValue(0.6),
    6,
    withValue(0.5),
    8,
    withValue(0.42),
    9,
    withValue(0.3),
  ];
}

/// Đang xem kết quả mô phỏng: chỉ giữ tỉnh mô phỏng, các tỉnh khác gần trong
/// suốt (Figma "Bấm Mô phỏng – chỉ giữ lại vùng đang mô phỏng").
List<Object> simulationFillOpacityExpression(String regionCode) => [
      'case',
      [
        '==',
        ['get', 'code'],
        regionCode
      ],
      0.78,
      0.04,
    ];

List<Object> communeFillOpacityExpression() {
  List<Object> withValue(double opacity) => [
        'case',
        ['has', 'value'],
        opacity,
        0.02,
      ];
  return [
    'step',
    ['zoom'],
    withValue(0.44),
    10,
    withValue(0.34),
    11,
    withValue(0.2),
    12,
    withValue(0.12),
    13,
    withValue(0.07),
  ];
}

class _MapOverlay {
  final Offset? anchor;
  final List<({SovereigntyLabelModel label, Offset at})> labels;

  const _MapOverlay(this.anchor, this.labels);

  static const _MapOverlay empty = _MapOverlay(null, []);

  /// So theo điểm ảnh làm tròn: lệch dưới 0.5 px thì không vẽ lại.
  static bool _near(Offset? a, Offset? b) =>
      a == b ||
      (a != null &&
          b != null &&
          (a.dx - b.dx).abs() < 0.5 &&
          (a.dy - b.dy).abs() < 0.5);

  @override
  bool operator ==(Object other) {
    if (other is! _MapOverlay ||
        !_near(anchor, other.anchor) ||
        labels.length != other.labels.length) {
      return false;
    }
    for (int i = 0; i < labels.length; i++) {
      if (!identical(labels[i].label, other.labels[i].label) ||
          !_near(labels[i].at, other.labels[i].at)) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(anchor, labels.length);
}

class _TimelineHost extends StatelessWidget {
  final String? layerLabel;

  const _TimelineHost({this.layerLabel});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final List<DateTime> times =
        context.select((WeatherMapRepositories p) => p.timeline);
    final int index = context.select((WeatherMapRepositories p) => p.timeIndex);
    final double position =
        context.select((WeatherMapRepositories p) => p.position);
    final bool playing =
        context.select((WeatherMapRepositories p) => p.playing);
    final WeatherMapRepositories repo = context.read<WeatherMapRepositories>();
    if (layerLabel == null) {
      return MapTimelineCompact(
        times: times,
        index: index,
        position: position,
        playing: playing,
        onTogglePlay: repo.togglePlay,
        onSeek: repo.seek,
      );
    }
    return MapTimelineBar(
      layerLabel: layerLabel!,
      times: times,
      index: index,
      position: position,
      playing: playing,
      onTogglePlay: repo.togglePlay,
      onSeek: repo.seek,
    );
  }
}

/// Thanh giờ của kết quả mô phỏng trong bảng chi tiết (cùng kiểu thanh dự báo).
class _SimulationTimelineHost extends StatelessWidget {
  const _SimulationTimelineHost();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final SimulationSeriesModel? series =
        context.select((WeatherMapRepositories p) => p.simSeries);
    final List<DateTime> times =
        series?.hours.map((h) => h.time).toList() ?? const <DateTime>[];
    final int index =
        context.select((WeatherMapRepositories p) => p.simHourIndex);
    final bool playing =
        context.select((WeatherMapRepositories p) => p.simPlaying);
    if (times.length < 2) return const SizedBox.shrink();
    final WeatherMapRepositories repo = context.read<WeatherMapRepositories>();
    return MapTimelineCompact(
      times: times,
      index: index,
      position: index.toDouble(),
      playing: playing,
      onTogglePlay: repo.toggleSimulationPlay,
      onSeek: repo.seekSimulationHour,
    );
  }
}
