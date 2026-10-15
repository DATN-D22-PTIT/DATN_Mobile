import 'map_weather_model.dart';

double? _toDouble(dynamic v) => v is num ? v.toDouble() : null;

/// Loại kết quả tìm kiếm (thứ tự nhóm hiển thị, như web).
class SearchItemType {
  SearchItemType._();

  static const String province = 'PROVINCE';
  static const String commune = 'COMMUNE';
  static const String landmark = 'LANDMARK';
  static const String poi = 'POI';
  static const String address = 'ADDRESS';

  static const List<String> order = [province, commune, landmark, poi, address];
}

/// Một gợi ý / kết quả của GET /geo/search/suggest và /geo/search.
class SearchItemModel {
  final String id;
  final String type;
  final String name;
  final String? subtitle;
  final double lat;
  final double lon;

  /// [minLon, minLat, maxLon, maxLat]
  final List<double>? bbox;
  final String? provinceCode;
  final String? communeCode;

  const SearchItemModel({
    required this.id,
    required this.type,
    required this.name,
    required this.lat,
    required this.lon,
    this.subtitle,
    this.bbox,
    this.provinceCode,
    this.communeCode,
  });

  factory SearchItemModel.fromJson(Map<String, dynamic> json) {
    final List<double>? bbox = (json['bbox'] as List<dynamic>?)
        ?.whereType<num>()
        .map((e) => e.toDouble())
        .toList();
    return SearchItemModel(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? SearchItemType.poi,
      name: json['name'] as String? ?? '',
      subtitle: json['subtitle'] as String?,
      lat: _toDouble(json['lat']) ?? 0,
      lon: _toDouble(json['lon']) ?? 0,
      bbox: bbox != null && bbox.length == 4 ? bbox : null,
      provinceCode: json['provinceCode'] as String?,
      communeCode: json['communeCode'] as String?,
    );
  }

  bool get isArea =>
      type == SearchItemType.province || type == SearchItemType.commune;
}

class SearchResponseModel {
  final List<SearchItemModel> items;

  const SearchResponseModel({required this.items});

  factory SearchResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> items = json['items'] as List<dynamic>? ?? const [];
    return SearchResponseModel(
      items: items
          .whereType<Map<String, dynamic>>()
          .map(SearchItemModel.fromJson)
          .toList(),
    );
  }
}

/// GET /geo/reverse và POST /geo/my-location.
class ReverseGeocodeModel {
  final double lat;
  final double lon;
  final bool? insideVietnam;
  final String? specialZone;
  final String? provinceCode;
  final String? provinceName;
  final String? communeCode;
  final String? communeName;
  final String? communeFullName;
  final String? displayName;
  final WeatherMetricsModel? weather;
  final DateTime? observedAt;

  const ReverseGeocodeModel({
    required this.lat,
    required this.lon,
    this.insideVietnam,
    this.specialZone,
    this.provinceCode,
    this.provinceName,
    this.communeCode,
    this.communeName,
    this.communeFullName,
    this.displayName,
    this.weather,
    this.observedAt,
  });

  factory ReverseGeocodeModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? province = json['province'] as Map<String, dynamic>?;
    final Map<String, dynamic>? commune = json['commune'] as Map<String, dynamic>?;
    final Map<String, dynamic>? weather = json['weather'] as Map<String, dynamic>?;
    return ReverseGeocodeModel(
      lat: _toDouble(json['lat']) ?? 0,
      lon: _toDouble(json['lon']) ?? 0,
      insideVietnam: json['insideVietnam'] as bool?,
      specialZone: json['specialZone'] as String?,
      provinceCode: province?['code'] as String?,
      provinceName: province?['name'] as String?,
      communeCode: commune?['code'] as String?,
      communeName: commune?['name'] as String?,
      communeFullName: commune?['fullName'] as String?,
      displayName: json['displayName'] as String?,
      weather: weather != null ? WeatherMetricsModel.fromJson(weather) : null,
      observedAt: weather?['observedAt'] is String
          ? DateTime.tryParse(weather!['observedAt'] as String)?.toLocal()
          : null,
    );
  }

  /// 'Phường Ba Đình · Hà Nội'
  String? get location {
    final List<String> parts = [
      if ((communeFullName ?? communeName)?.isNotEmpty ?? false)
        (communeFullName ?? communeName)!,
      if (provinceName?.isNotEmpty ?? false) provinceName!,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}
