import 'map_weather_model.dart';

/// Đối tượng đang chọn trên bản đồ (như `selection.kind` của web).
enum MapSelectionKind { province, commune, place, location }

/// Thông tin hiển thị ở ghim + callout + bảng chi tiết.
class MapSelectionModel {
  /// Mỗi lựa chọn có token riêng: phản hồi muộn của lựa chọn cũ không ghi đè.
  final int token;
  final MapSelectionKind kind;
  final double lat;
  final double lon;
  final String title;
  final String? subtitle;
  final String? provinceCode;

  /// Mã xã/phường khi đối tượng chọn ở mức xã (bấm xã, tìm kiếm, định vị).
  final String? communeCode;

  /// 'HOANG_SA' / 'TRUONG_SA' khi chọn quần đảo: chỉ dùng thời tiết tại quần
  /// đảo, không lấy số liệu đất liền của tỉnh quản lý bù vào.
  final String? specialZone;
  final WeatherMetricsModel? metrics;
  final DateTime? observedAt;
  final String? source;
  final bool loading;
  final bool outsideVietnam;

  const MapSelectionModel({
    required this.token,
    required this.kind,
    required this.lat,
    required this.lon,
    required this.title,
    this.subtitle,
    this.provinceCode,
    this.communeCode,
    this.specialZone,
    this.metrics,
    this.observedAt,
    this.source,
    this.loading = false,
    this.outsideVietnam = false,
  });

  bool get hasWeather => metrics?.temp != null || metrics?.humidity != null;

  MapSelectionModel copyWith({
    String? title,
    String? subtitle,
    String? provinceCode,
    String? communeCode,
    String? specialZone,
    WeatherMetricsModel? metrics,
    DateTime? observedAt,
    String? source,
    bool? loading,
    bool? outsideVietnam,
  }) {
    return MapSelectionModel(
      token: token,
      kind: kind,
      lat: lat,
      lon: lon,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      provinceCode: provinceCode ?? this.provinceCode,
      communeCode: communeCode ?? this.communeCode,
      specialZone: specialZone ?? this.specialZone,
      metrics: metrics ?? this.metrics,
      observedAt: observedAt ?? this.observedAt,
      source: source ?? this.source,
      loading: loading ?? this.loading,
      outsideVietnam: outsideVietnam ?? this.outsideVietnam,
    );
  }
}
