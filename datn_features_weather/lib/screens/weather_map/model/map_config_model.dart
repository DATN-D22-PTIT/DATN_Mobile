import 'package:datn_utilities/index.dart';

/// Một mốc của thang màu lớp dữ liệu: giá trị (đơn vị gốc của lớp) -> màu hex.
///
/// Màu là dữ liệu cấu hình (GET /map/config, collection weather_layer_configs),
/// không phải màu giao diện, nên giữ dạng chuỗi `#rrggbb` để đưa thẳng vào
/// biểu thức MapLibre.
class MapColorStop {
  final double value;
  final String hex;

  const MapColorStop(this.value, this.hex);
}

/// Lớp dữ liệu tô màu trên bản đồ (UC1.2), khớp `MAP_LAYERS` của web.
class MapLayerModel {
  final String key;
  final String label;
  final String unit;

  /// Tên chỉ số trong `/map/weather/all` (metrics.*), dùng khi `/map/weather`
  /// chưa có giá trị của tỉnh.
  final String metricField;
  final List<MapColorStop> stops;
  final List<double> ticks;

  const MapLayerModel({
    required this.key,
    required this.label,
    required this.unit,
    required this.metricField,
    required this.stops,
    required this.ticks,
  });

  double get minValue => stops.first.value;

  double get maxValue => stops.last.value;

  /// Tiêu đề chú giải: 'Nhiệt độ (°C)'.
  String get legendTitle => unit.isEmpty ? label : '$label ($unit)';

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

/// Các lớp hiển thị trên mobile (theo Figma: Nhiệt độ, Mây, Gió, Lượng mưa).
/// Giá trị mặc định trùng `constants/mapLayers.js` của web; khi có cấu hình
/// backend thì [MapLayerCatalog.merge] ghi đè unit/stops/ticks.
class MapLayerCatalog {
  MapLayerCatalog._();

  static const String defaultKey = 'temp';

  static const List<MapLayerModel> defaults = [
    MapLayerModel(
      key: 'temp',
      label: LocaleKeys.mapLayerTemp,
      unit: '°C',
      metricField: 'temp',
      stops: [
        MapColorStop(-10, '#3b82f6'),
        MapColorStop(0, '#22d3ee'),
        MapColorStop(15, '#4ade80'),
        MapColorStop(25, '#facc15'),
        MapColorStop(32, '#f97316'),
        MapColorStop(45, '#dc2626'),
      ],
      ticks: [-10, 0, 15, 30, 45],
    ),
    MapLayerModel(
      key: 'cloud',
      label: LocaleKeys.mapLayerCloud,
      unit: '%',
      metricField: 'cloudCover',
      stops: [
        MapColorStop(0, '#e0f2fe'),
        MapColorStop(40, '#a5b4c8'),
        MapColorStop(100, '#475569'),
      ],
      ticks: [0, 25, 50, 75, 100],
    ),
    MapLayerModel(
      key: 'wind',
      label: LocaleKeys.mapLayerWind,
      unit: 'km/h',
      metricField: 'windSpeed',
      stops: [
        MapColorStop(0, '#d1fae5'),
        MapColorStop(10, '#34d399'),
        MapColorStop(20, '#0ea5e9'),
        MapColorStop(30, '#6366f1'),
        MapColorStop(50, '#a21caf'),
      ],
      ticks: [0, 10, 20, 30, 50],
    ),
    MapLayerModel(
      key: 'rain',
      label: LocaleKeys.mapLayerRain,
      unit: 'mm',
      metricField: 'precipitation',
      stops: [
        MapColorStop(0, '#eef2f7'),
        MapColorStop(1, '#bae6fd'),
        MapColorStop(5, '#38bdf8'),
        MapColorStop(15, '#2563eb'),
        MapColorStop(30, '#7c3aed'),
        MapColorStop(50, '#be185d'),
      ],
      ticks: [0, 5, 15, 30, 50],
    ),
  ];

  static final RegExp _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

  /// Ghép cấu hình lớp từ backend vào giá trị mặc định (như `mergeLayerConfig`
  /// của web): giữ thứ tự + nhãn cục bộ; lớp bị quản trị viên tắt (không có
  /// trong danh sách backend) thì ẩn; không còn lớp nào thì dùng mặc định.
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
    if (raw is! List) return const [];
    final List<MapColorStop> stops = [];
    for (final dynamic item in raw) {
      if (item is! List || item.length < 2) return const [];
      final num? value = item[0] is num ? item[0] as num : num.tryParse('${item[0]}');
      final dynamic color = item[1];
      if (value == null || color is! String || !_hex.hasMatch(color)) {
        return const [];
      }
      stops.add(MapColorStop(value.toDouble(), color));
    }
    stops.sort((a, b) => a.value.compareTo(b.value));
    return stops;
  }
}

/// Khung nhìn mặc định (`view` của /map/config). Toạ độ backend theo [lat, lon].
class MapViewModel {
  final double centerLat;
  final double centerLon;
  final double zoom;
  final double minZoom;
  final double maxZoom;

  /// Khung giới hạn kéo bản đồ: [south, west, north, east].
  final List<double> maxBounds;

  const MapViewModel({
    required this.centerLat,
    required this.centerLon,
    required this.zoom,
    required this.minZoom,
    required this.maxZoom,
    required this.maxBounds,
  });

  static const MapViewModel defaults = MapViewModel(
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
    final List<double>? sw = bounds != null && bounds.length == 2 ? _latLng(bounds[0]) : null;
    final List<double>? ne = bounds != null && bounds.length == 2 ? _latLng(bounds[1]) : null;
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

/// Bản đồ nền vector (style MapLibre đã vá chủ quyền ở service1).
class MapBasemapModel {
  /// Đường dẫn style (thường là tương đối: `/api/v1/map/style.json`).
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

/// Cấu hình bản đồ (GET /map/config). Lỗi mạng thì dùng [MapConfigModel.defaults]
/// (như web) để bản đồ vẫn hiển thị được.
class MapConfigModel {
  final MapBasemapModel? basemap;
  final MapViewModel view;
  final List<MapLayerModel> layers;

  /// Từ mức zoom này hiển thị lớp xã/phường (mặc định 9, như web).
  final double communeMinZoom;

  /// Nhãn chủ quyền Hoàng Sa / Trường Sa / Biển Đông (`sovereigntyLabels`).
  final List<SovereigntyLabelModel> sovereigntyLabels;

  const MapConfigModel({
    required this.view,
    required this.layers,
    this.basemap,
    this.communeMinZoom = defaultCommuneMinZoom,
    this.sovereigntyLabels = SovereigntyLabelModel.defaults,
  });

  static const double defaultCommuneMinZoom = 9;

  static const MapConfigModel defaults = MapConfigModel(
    view: MapViewModel.defaults,
    layers: MapLayerCatalog.defaults,
  );

  factory MapConfigModel.fromJson(Map<String, dynamic> json) {
    return MapConfigModel(
      basemap: MapBasemapModel.fromJson(json['basemap'] as Map<String, dynamic>?),
      view: MapViewModel.fromJson(json['view'] as Map<String, dynamic>?),
      layers: MapLayerCatalog.merge(json['layers'] as List<dynamic>?),
      communeMinZoom:
          (json['communeMinZoom'] as num?)?.toDouble() ?? defaultCommuneMinZoom,
      sovereigntyLabels:
          SovereigntyLabelModel.listFrom(json['sovereigntyLabels'] as List<dynamic>?),
    );
  }
}

/// Nhãn chủ quyền biển đảo (như `SovereigntyLabels` của web): bản đồ nền đã
/// ẩn mọi nhãn trong vùng Hoàng Sa / Trường Sa nên app tự vẽ nhãn này.
class SovereigntyLabelModel {
  final String text;
  final double lat;
  final double lon;

  /// Ẩn khi zoom nhỏ hơn mức này.
  final double minZoom;

  /// 'ARCHIPELAGO' (quần đảo) hoặc 'SEA' (biển).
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

  /// Mặc định trùng nội dung backend trả về (`DEFAULT_SOVEREIGNTY_LABELS` web).
  static const List<SovereigntyLabelModel> defaults = [
    SovereigntyLabelModel(
        text: LocaleKeys.mapSovereigntyHoangSa, lat: 16.5, lon: 112.0),
    SovereigntyLabelModel(
        text: LocaleKeys.mapSovereigntyTruongSa, lat: 10.0, lon: 114.3),
    SovereigntyLabelModel(
        text: LocaleKeys.mapSovereigntyEastSea, lat: 13.2, lon: 113.2, kind: kindSea),
  ];

  static List<SovereigntyLabelModel> listFrom(List<dynamic>? json) {
    final List<SovereigntyLabelModel> labels = [];
    for (final Map<String, dynamic> e
        in (json ?? const []).whereType<Map<String, dynamic>>()) {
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
