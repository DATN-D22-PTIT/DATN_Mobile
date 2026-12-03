import 'package:datn_utilities/index.dart';

class MapColorStop {
  final double value;
  final String hex;

  const MapColorStop(this.value, this.hex);
}

class MapLayerModel {
  final String key;
  final String _label;
  String get label => switch (key) {
        'temp' => LocaleKeys.mapLayerTemp,
        'wind' => LocaleKeys.mapLayerWind,
        'rain' => LocaleKeys.mapLayerRain,
        'cloud' => LocaleKeys.mapLayerCloud,
        'uv' => LocaleKeys.mapLayerUv,
        'thunder' => LocaleKeys.mapLayerThunder,
        _ => _label
      };
  final String unit;

  final String metricField;
  final List<MapColorStop> stops;
  final List<double> ticks;

  const MapLayerModel({
    required this.key,
    required String label,
    required this.unit,
    required this.metricField,
    required this.stops,
    required this.ticks,
  }) : _label = label;

  double get minValue => stops.first.value;

  double get maxValue => stops.last.value;

  String get displayUnit => key == 'temp'
      ? PersonalPreferences.instance.temperatureUnit
      : key == 'wind'
          ? PersonalPreferences.instance.windLabel
          : unit;
  double displayValue(double value) => key == 'temp'
      ? PersonalPreferences.instance.temperature(value)
      : key == 'wind'
          ? (unit == 'm/s'
              ? PersonalPreferences.instance.windFromMs(value)
              : PersonalPreferences.instance.windFromKmh(value))
          : value;
  String get legendTitle =>
      displayUnit.isEmpty ? label : '$label ($displayUnit)';

  MapLayerModel copyWith({
    String? unit,
    String? metricField,
    List<MapColorStop>? stops,
    List<double>? ticks,
  }) {
    return MapLayerModel(
      key: key,
      label: label,
      unit: unit ?? this.unit,
      metricField: metricField ?? this.metricField,
      stops: stops ?? this.stops,
      ticks: ticks ?? this.ticks,
    );
  }
}

class MapLayerCatalog {
  MapLayerCatalog._();

  static const String defaultKey = 'temp';

  static List<MapLayerModel> get defaults => [
        MapLayerModel(
            key: 'temp',
            label: LocaleKeys.mapLayerTemp,
            unit: '°C',
            metricField: 'temp',
            stops: [
              const MapColorStop(-10, '#3b82f6'),
              const MapColorStop(0, '#22d3ee'),
              const MapColorStop(15, '#4ade80'),
              const MapColorStop(25, '#facc15'),
              const MapColorStop(32, '#f97316'),
              const MapColorStop(45, '#dc2626')
            ],
            ticks: [
              -10,
              0,
              15,
              30,
              45
            ]),
        MapLayerModel(
            key: 'rain',
            label: LocaleKeys.mapLayerRain,
            unit: 'mm',
            metricField: 'precipitation',
            stops: [
              const MapColorStop(0, '#eef2f7'),
              const MapColorStop(1, '#bae6fd'),
              const MapColorStop(5, '#38bdf8'),
              const MapColorStop(15, '#2563eb'),
              const MapColorStop(30, '#7c3aed'),
              const MapColorStop(50, '#be185d')
            ],
            ticks: [
              0,
              5,
              15,
              30,
              50
            ]),
        MapLayerModel(
            key: 'wind',
            label: LocaleKeys.mapLayerWind,
            unit: 'km/h',
            metricField: 'windSpeed',
            stops: [
              const MapColorStop(0, '#d1fae5'),
              const MapColorStop(10, '#34d399'),
              const MapColorStop(20, '#0ea5e9'),
              const MapColorStop(30, '#6366f1'),
              const MapColorStop(50, '#a21caf')
            ],
            ticks: [
              0,
              10,
              20,
              30,
              50
            ]),
        MapLayerModel(
            key: 'cloud',
            label: LocaleKeys.mapLayerCloud,
            unit: '%',
            metricField: 'cloudCover',
            stops: [
              const MapColorStop(0, '#e0f2fe'),
              const MapColorStop(40, '#a5b4c8'),
              const MapColorStop(100, '#475569')
            ],
            ticks: [
              0,
              25,
              50,
              75,
              100
            ]),
        MapLayerModel(
            key: 'thunder',
            label: LocaleKeys.mapLayerThunder,
            unit: 'J/kg',
            metricField: 'cape',
            stops: [
              const MapColorStop(0, '#eef2f7'),
              const MapColorStop(300, '#a7f3d0'),
              const MapColorStop(1000, '#facc15'),
              const MapColorStop(2500, '#f97316'),
              const MapColorStop(3500, '#dc2626'),
              const MapColorStop(5000, '#7e22ce')
            ],
            ticks: [
              0,
              1000,
              2500,
              5000
            ]),
        MapLayerModel(
            key: 'uv',
            label: LocaleKeys.mapLayerUv,
            unit: '',
            metricField: 'uvIndex',
            stops: [
              const MapColorStop(0, '#4ade80'),
              const MapColorStop(3, '#facc15'),
              const MapColorStop(6, '#f97316'),
              const MapColorStop(8, '#dc2626'),
              const MapColorStop(11, '#7e22ce'),
              const MapColorStop(14, '#581c87')
            ],
            ticks: [
              0,
              3,
              6,
              8,
              11,
              14
            ]),
      ];

  static final RegExp _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

  static List<MapLayerModel> merge(List<dynamic>? serverLayers) {
    if (serverLayers == null || serverLayers.isEmpty) return defaults;
    final List<MapLayerModel> merged = [];
    for (final MapLayerModel base in defaults) {
      final Map<String, dynamic>? server = serverLayers
          .whereType<Map<String, dynamic>>()
          .where((s) => s['key'] == base.key)
          .firstOrNull;
      if (server == null) continue;

      List<MapColorStop> stops = base.stops;
      final List<MapColorStop> parsed = _parseStops(server['stops']);
      if (parsed.length >= 2) stops = parsed;

      final double min = stops.first.value;
      final double max = stops.last.value;
      List<double> ticks = (server['ticks'] as List<dynamic>?)
              ?.whereType<num>()
              .map((t) => t.toDouble())
              .where((t) => t >= min && t <= max)
              .toList() ??
          base.ticks.where((t) => t >= min && t <= max).toList();
      if (ticks.isEmpty) ticks = [min, max];

      merged.add(base.copyWith(
        unit: server['unit'] as String?,
        metricField: server['metricField'] as String?,
        stops: stops,
        ticks: ticks,
      ));
    }
    return merged.isEmpty ? defaults : merged;
  }

  static List<MapColorStop> _parseStops(dynamic raw) {
    if (raw is! List) return [];
    final List<MapColorStop> stops = [];
    for (final dynamic item in raw) {
      if (item is! List || item.length < 2) return [];
      final num? value =
          item[0] is num ? item[0] as num : num.tryParse('${item[0]}');
      final dynamic color = item[1];
      if (value == null || color is! String || !_hex.hasMatch(color)) {
        return [];
      }
      stops.add(MapColorStop(value.toDouble(), color));
    }
    stops.sort((a, b) => a.value.compareTo(b.value));
    return stops;
  }
}

class MapViewModel {
  final double centerLat;
  final double centerLon;
  final double zoom;
  final double minZoom;
  final double maxZoom;

  final List<double> maxBounds;

  const MapViewModel({
    required this.centerLat,
    required this.centerLon,
    required this.zoom,
    required this.minZoom,
    required this.maxZoom,
    required this.maxBounds,
  });

  static MapViewModel defaults = const MapViewModel(
    centerLat: 16.2,
    centerLon: 106.3,
    zoom: 5.5,
    minZoom: 4,
    maxZoom: 18,
    maxBounds: [3, 98, 25, 122],
  );

  factory MapViewModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return defaults;
    final List<double>? center = _latLng(json['center']);
    final List<dynamic>? bounds = json['maxBounds'] as List<dynamic>?;
    final List<double>? sw =
        bounds != null && bounds.length == 2 ? _latLng(bounds[0]) : null;
    final List<double>? ne =
        bounds != null && bounds.length == 2 ? _latLng(bounds[1]) : null;
    return MapViewModel(
      centerLat: center?[0] ?? defaults.centerLat,
      centerLon: center?[1] ?? defaults.centerLon,
      zoom: (json['zoom'] as num?)?.toDouble() ?? defaults.zoom,
      minZoom: (json['minZoom'] as num?)?.toDouble() ?? defaults.minZoom,
      maxZoom: (json['maxZoom'] as num?)?.toDouble() ?? defaults.maxZoom,
      maxBounds: sw != null && ne != null
          ? [sw[0], sw[1], ne[0], ne[1]]
          : defaults.maxBounds,
    );
  }

  static List<double>? _latLng(dynamic raw) {
    if (raw is! List || raw.length != 2) return null;
    if (raw[0] is! num || raw[1] is! num) return null;
    return [(raw[0] as num).toDouble(), (raw[1] as num).toDouble()];
  }
}

class MapBasemapModel {
  final String styleUrl;
  final String? darkStyleUrl;
  final String? attribution;

  const MapBasemapModel({
    required this.styleUrl,
    this.darkStyleUrl,
    this.attribution,
  });

  static MapBasemapModel? fromJson(Map<String, dynamic>? json) {
    final String? styleUrl = json?['styleUrl'] as String?;
    if (styleUrl == null || styleUrl.isEmpty) return null;
    return MapBasemapModel(
      styleUrl: styleUrl,
      darkStyleUrl: json?['darkStyleUrl'] as String?,
      attribution: json?['attribution'] as String?,
    );
  }
}

class MapConfigModel {
  final MapBasemapModel? basemap;
  final MapViewModel view;
  final List<MapLayerModel> layers;

  final double communeMinZoom;

  final List<SovereigntyLabelModel>? _sovereigntyLabels;
  List<SovereigntyLabelModel> get sovereigntyLabels =>
      _sovereigntyLabels ?? SovereigntyLabelModel.defaults;

  const MapConfigModel({
    required this.view,
    required this.layers,
    this.basemap,
    this.communeMinZoom = defaultCommuneMinZoom,
    List<SovereigntyLabelModel>? sovereigntyLabels,
  }) : _sovereigntyLabels = sovereigntyLabels;

  static const double defaultCommuneMinZoom = 9;

  static MapConfigModel defaults = MapConfigModel(
    view: MapViewModel.defaults,
    layers: MapLayerCatalog.defaults,
  );

  factory MapConfigModel.fromJson(Map<String, dynamic> json) {
    return MapConfigModel(
      basemap:
          MapBasemapModel.fromJson(json['basemap'] as Map<String, dynamic>?),
      view: MapViewModel.fromJson(json['view'] as Map<String, dynamic>?),
      layers: MapLayerCatalog.merge(json['layers'] as List<dynamic>?),
      communeMinZoom:
          (json['communeMinZoom'] as num?)?.toDouble() ?? defaultCommuneMinZoom,
      sovereigntyLabels: SovereigntyLabelModel.listFrom(
          json['sovereigntyLabels'] as List<dynamic>?),
    );
  }
}

class SovereigntyLabelModel {
  final String text;
  final double lat;
  final double lon;

  final double minZoom;

  final String kind;

  const SovereigntyLabelModel({
    required this.text,
    required this.lat,
    required this.lon,
    this.minZoom = 4,
    this.kind = kindArchipelago,
  });

  static const String kindArchipelago = 'ARCHIPELAGO';
  static const String kindSea = 'SEA';

  bool get isSea => kind == kindSea;

  static List<SovereigntyLabelModel> get defaults => [
        SovereigntyLabelModel(
            text: LocaleKeys.mapSovereigntyHoangSa, lat: 16.5, lon: 112.0),
        SovereigntyLabelModel(
            text: LocaleKeys.mapSovereigntyTruongSa, lat: 10.0, lon: 114.3),
        SovereigntyLabelModel(
            text: LocaleKeys.mapSovereigntyEastSea,
            lat: 13.2,
            lon: 113.2,
            kind: kindSea),
      ];

  static List<SovereigntyLabelModel> listFrom(List<dynamic>? json) {
    final List<SovereigntyLabelModel> labels = [];
    for (final Map<String, dynamic> e
        in (json ?? []).whereType<Map<String, dynamic>>()) {
      final String text = e['text'] as String? ?? '';
      final double? lat = (e['lat'] as num?)?.toDouble();
      final double? lon = (e['lon'] as num?)?.toDouble();
      if (text.isEmpty || lat == null || lon == null) continue;
      labels.add(SovereigntyLabelModel(
        text: text,
        lat: lat,
        lon: lon,
        minZoom: (e['minZoom'] as num?)?.toDouble() ?? 4,
        kind: e['kind'] as String? ?? kindArchipelago,
      ));
    }
    return labels.isEmpty ? defaults : labels;
  }
}
