/// Thuộc tính một tỉnh/thành trong GeoJSON ranh giới (34 tỉnh sau sáp nhập).
class ProvinceModel {
  final String code;
  final String name;
  final String? fullName;
  final String? unitType;

  /// Vùng: 'Miền Bắc' / 'Miền Trung' / 'Tây Nguyên' / 'Miền Nam'.
  final String? region;
  final double? centroidLat;
  final double? centroidLon;

  /// [minLon, minLat, maxLon, maxLat]
  final List<double>? bbox;

  const ProvinceModel({
    required this.code,
    required this.name,
    this.fullName,
    this.unitType,
    this.region,
    this.centroidLat,
    this.centroidLon,
    this.bbox,
  });

  factory ProvinceModel.fromProperties(Map<String, dynamic> p) {
    final List<dynamic>? centroid = p['centroid'] as List<dynamic>?;
    final List<double>? bbox = (p['bbox'] as List<dynamic>?)
        ?.whereType<num>()
        .map((e) => e.toDouble())
        .toList();
    return ProvinceModel(
      code: p['code'] as String? ?? '',
      name: p['name'] as String? ?? '',
      fullName: p['fullName'] as String?,
      unitType: p['unitType'] as String?,
      region: p['region'] as String?,
      centroidLon: centroid != null && centroid.length == 2
          ? (centroid[0] as num?)?.toDouble()
          : null,
      centroidLat: centroid != null && centroid.length == 2
          ? (centroid[1] as num?)?.toDouble()
          : null,
      bbox: bbox != null && bbox.length == 4 ? bbox : null,
    );
  }
}

/// GET /map/boundaries/provinces: GeoJSON FeatureCollection thô (không bọc
/// ApiResponse), toạ độ [lon, lat], Polygon / MultiPolygon.
class ProvinceBoundariesModel {
  final Map<String, dynamic> geojson;
  final Map<String, ProvinceModel> byCode;

  const ProvinceBoundariesModel({required this.geojson, required this.byCode});

  factory ProvinceBoundariesModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> features = json['features'] as List<dynamic>? ?? const [];
    final Map<String, ProvinceModel> byCode = {};
    for (final Map<String, dynamic> f
        in features.whereType<Map<String, dynamic>>()) {
      final Map<String, dynamic>? props = f['properties'] as Map<String, dynamic>?;
      if (props == null) continue;
      final ProvinceModel province = ProvinceModel.fromProperties(props);
      if (province.code.isNotEmpty) byCode[province.code] = province;
    }
    return ProvinceBoundariesModel(geojson: json, byCode: byCode);
  }

  List<Map<String, dynamic>> get features => (geojson['features']
              as List<dynamic>? ??
          const [])
      .whereType<Map<String, dynamic>>()
      .toList();

  bool get isEmpty => byCode.isEmpty;
}

/// GET /map/boundaries/provinces/{code}/communes: GeoJSON xã/phường/đặc khu
/// của một tỉnh (properties: code, name, fullName, unitType, provinceCode...).
class CommuneBoundariesModel {
  final String provinceCode;
  final List<Map<String, dynamic>> features;

  const CommuneBoundariesModel({required this.provinceCode, required this.features});

  factory CommuneBoundariesModel.fromJson(String provinceCode, Map<String, dynamic> json) {
    return CommuneBoundariesModel(
      provinceCode: provinceCode,
      features: (json['features'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList(),
    );
  }
}
