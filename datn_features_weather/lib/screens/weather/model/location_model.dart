/// Địa điểm hành chính (UC2.1) trả về từ service2.
class LocationModel {
  final String locationId;
  final String name;
  final String? fullName;
  final String? level;
  final double? lat;
  final double? lon;

  const LocationModel({
    required this.locationId,
    required this.name,
    this.fullName,
    this.level,
    this.lat,
    this.lon,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      locationId: json['locationId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      fullName: json['fullName'] as String?,
      level: json['level'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
    );
  }

  String get displayName =>
      (fullName != null && fullName!.isNotEmpty) ? fullName! : name;
}
