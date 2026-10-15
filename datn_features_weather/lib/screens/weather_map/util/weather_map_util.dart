import 'dart:math' as math;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_config_model.dart';
import '../model/map_weather_model.dart';

/// Khung nhìn bao cả đất liền, Quần đảo Hoàng Sa và Quần đảo Trường Sa
/// (VIETNAM_BOUNDS của web): [south, west, north, east].
const List<double> kVietnamBounds = [6.5, 102.0, 23.5, 117.8];

/// Đất liền Việt Nam (không gồm Hoàng Sa, Trường Sa): [south, west, north, east].
const List<double> kVietnamMainlandBounds = [8.4, 102.1, 23.4, 109.5];

/// Quần đảo của Việt Nam ngoài khơi: bấm vào vùng này (kể cả mặt biển quanh
/// đảo) thì hiện tên quần đảo + thời tiết tại quần đảo, không phải của tỉnh.
class SovereigntyZone {
  /// Trùng `specialZone` của /geo/reverse.
  final String code;
  final String name;
  final String subtitle;
  final String provinceCode;

  /// [minLat, minLon, maxLat, maxLon]
  final List<double> bounds;

  /// Điểm lấy thời tiết (trùng điểm biển của backend).
  final double lat;
  final double lon;

  const SovereigntyZone({
    required this.code,
    required this.name,
    required this.subtitle,
    required this.provinceCode,
    required this.bounds,
    required this.lat,
    required this.lon,
  });

  bool contains(double lat, double lon) =>
      lat >= bounds[0] && lat <= bounds[2] && lon >= bounds[1] && lon <= bounds[3];
}

const List<SovereigntyZone> kSovereigntyZones = [
  SovereigntyZone(
    code: 'HOANG_SA',
    name: LocaleKeys.mapIslandHoangSa,
    subtitle: LocaleKeys.mapZoneHoangSa,
    provinceCode: '48',
    bounds: [15.5, 110.9, 17.4, 113.2],
    lat: 16.6,
    lon: 112.0,
  ),
  SovereigntyZone(
    code: 'TRUONG_SA',
    name: LocaleKeys.mapIslandTruongSa,
    subtitle: LocaleKeys.mapZoneTruongSa,
    provinceCode: '56',
    bounds: [6.5, 111.2, 12.0, 117.0],
    lat: 8.6,
    lon: 111.8,
  ),
];

SovereigntyZone? sovereigntyZoneAt(double lat, double lon) {
  for (final SovereigntyZone z in kSovereigntyZones) {
    if (z.contains(lat, lon)) return z;
  }
  return null;
}

SovereigntyZone? sovereigntyZoneByCode(String? code) {
  if (code == null) return null;
  for (final SovereigntyZone z in kSovereigntyZones) {
    if (z.code == code) return z;
  }
  return null;
}

/// Vùng của tỉnh theo mã khi GeoJSON chưa có thuộc tính `region` (REGION_BY_CODE
/// của web).
const Map<String, List<String>> kRegionByProvinceCode = {
  'Miền Bắc': ['01', '04', '08', '11', '12', '14', '15', '19', '20', '22', '24', '25', '31', '33', '37'],
  'Miền Trung': ['38', '40', '42', '44', '46', '48', '51', '56'],
  'Tây Nguyên': ['52', '66', '68'],
  'Miền Nam': ['75', '79', '80', '82', '86', '91', '92', '96'],
};

String? regionOfProvinceCode(String code) {
  for (final MapEntry<String, List<String>> e in kRegionByProvinceCode.entries) {
    if (e.value.contains(code)) return e.key;
  }
  return null;
}

/// Camera vừa khít toàn bộ đất liền Việt Nam (xem [fitBoundsCamera]).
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

/// Camera (tâm + zoom) để khung [bounds] = [south, west, north, east] vừa khít
/// vùng hiển thị [size] trừ [padding] (chỗ thanh tìm kiếm, nút bên phải...).
/// Tính theo phép chiếu Mercator của MapLibre (thế giới rộng 512 điểm ở zoom 0)
/// nên dùng được ngay cho `initialCameraPosition`, không phải chờ bản đồ dựng xong.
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

  // Số điểm của cả thế giới ở mức zoom cần tìm.
  final double world = math.min(availW / (xE - xW), availH / (yS - yN));
  final double zoom =
      (math.log(world / 512) / math.ln2).clamp(minZoom, maxZoom).toDouble();
  final double worldAtZoom = 512 * math.pow(2, zoom).toDouble();

  // Dịch tâm để khung nằm giữa vùng còn trống (không bị thanh trên che).
  final double cx = (xW + xE) / 2 - (padding.left - padding.right) / 2 / worldAtZoom;
  final double cy = (yN + yS) / 2 - (padding.top - padding.bottom) / 2 / worldAtZoom;
  final double lon = cx * 360 - 180;
  final double n = math.pi * (1 - 2 * cy);
  final double lat = math.atan((math.exp(n) - math.exp(-n)) / 2) * 180 / math.pi;
  return (lat: lat, lon: lon, zoom: zoom);
}

/// Màu giao diện -> chuỗi `#rrggbb` cho biểu thức / style MapLibre.
String colorToHex(Color color) {
  final int argb = color.toARGB32();
  return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}

/// Style tối giản khi chưa lấy được style bản đồ nền từ /map/config (web khi
/// đó cũng không hiện nền vector bên ngoài, chỉ còn lớp tỉnh).
String fallbackMapStyle() {
  final String bg = colorToHex(ColorApp.mapFallbackBackground);
  return '{"version":8,"sources":{},"layers":[{"id":"background",'
      '"type":"background","paint":{"background-color":"$bg"}}]}';
}

/// Biểu thức màu tô tỉnh: nội suy tuyến tính theo thang màu của lớp; tỉnh
/// chưa có giá trị dùng màu "không có dữ liệu" (như `colorFor` của web).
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

/// Độ đậm lớp tỉnh theo mức zoom (useChoroplethStyles của web): có bản đồ nền
/// thì nhạt dần khi phóng to; tỉnh chưa có giá trị tối đa 0.2; tỉnh đang hiện
/// lớp xã/phường (thuộc tính `covered`) gần như trong suốt, chỉ còn viền.
List<Object> provinceFillOpacityExpression({required bool hasBasemap}) {
  List<Object> withValue(double opacity) => [
        'case',
        ['==', ['get', 'covered'], true],
        0.03,
        ['has', 'value'],
        opacity,
        opacity < 0.2 ? opacity : 0.2,
      ];
  if (!hasBasemap) {
    return ['step', ['zoom'], withValue(0.82), 8, withValue(0.6)];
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

/// Độ đậm lớp xã/phường theo zoom (communeFill của web): phóng to thì nhạt dần
/// để lộ đường phố; xã chưa có giá trị gần như trong suốt.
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

/// Hai khung [minLon, minLat, maxLon, maxLat] có giao nhau không.
bool bboxIntersects(List<double> a, List<double> b) =>
    a[0] <= b[2] && a[2] >= b[0] && a[1] <= b[3] && a[3] >= b[1];

/// Bình phương khoảng cách (độ) từ tâm khung tới điểm - chỉ dùng để sắp xếp.
double bboxCenterDistance2(List<double> box, double lat, double lon) {
  final double dLon = (box[0] + box[2]) / 2 - lon;
  final double dLat = (box[1] + box[3]) / 2 - lat;
  return dLon * dLon + dLat * dLat;
}

/// Vị trí tương đối (0..1) của một giá trị trên thang màu của lớp.
double layerFraction(MapLayerModel layer, double value) {
  final double span = layer.maxValue - layer.minValue;
  if (span <= 0) return 0;
  return ((value - layer.minValue) / span).clamp(0.0, 1.0);
}

String formatTick(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);

String formatTempUnit(double? celsius) =>
    celsius == null ? '--' : '${celsius.round()}°C';

String formatTempDegree(double? celsius) =>
    celsius == null ? '--' : '${celsius.round()}°';

String formatPercent(double? value) =>
    value == null ? '--' : '${value.round()}%';

String formatWindKmh(double? kmh) => kmh == null ? '--' : '${kmh.round()} km/h';

String formatPressureHpa(double? hpa) =>
    hpa == null ? '--' : '${hpa.round()} hPa';

String formatPrecipMm(double? mm) =>
    mm == null ? '--' : '${mm.toStringAsFixed(1)} mm';

String formatUvLevel(double? uv) {
  if (uv == null) return '--';
  final String level;
  if (uv < 3) {
    level = LocaleKeys.uvLevelLow;
  } else if (uv < 6) {
    level = LocaleKeys.uvLevelModerate;
  } else if (uv < 8) {
    level = LocaleKeys.uvLevelHigh;
  } else if (uv < 11) {
    level = LocaleKeys.uvLevelVeryHigh;
  } else {
    level = LocaleKeys.uvLevelExtreme;
  }
  return '${uv.round()} ($level)';
}

/// Hướng gió (độ, hướng gió thổi đến từ) -> viết tắt 8 hướng: 'ĐB'.
String? windDirectionShort(double? degrees) {
  if (degrees == null) return null;
  final int index = ((((degrees % 360) + 360) % 360) / 45).round() % 8;
  return LocaleKeys.windDirectionsShort[index];
}

/// Nhãn ô gió: 'Gió (ĐB)'.
String windLabel(double? degrees) {
  final String? dir = windDirectionShort(degrees);
  return dir == null ? LocaleKeys.mapMetricWind : '${LocaleKeys.mapMetricWind} ($dir)';
}

/// Mô tả mã thời tiết WMO (describeWeather của web).
String describeWeatherCode(int? code, {bool? isDay}) {
  if (code == null) return LocaleKeys.wmoUnknown;
  if (code == 0 && (isDay ?? true)) return LocaleKeys.wmoClearDay;
  return LocaleKeys.wmo[code] ?? LocaleKeys.wmoUnknown;
}

/// Icon theo nhóm mã WMO (WMO_ICON của web).
IconData weatherCodeIcon(int? code, {bool? isDay}) {
  final bool day = isDay ?? true;
  if (code == null) return Icons.cloud_outlined;
  if (code == 0) return day ? Icons.wb_sunny_outlined : Icons.nightlight_outlined;
  if (code == 1 || code == 2) return day ? Icons.wb_cloudy_outlined : Icons.cloud_outlined;
  if (code >= 95 || code == 82) return Icons.thunderstorm_outlined;
  if ((code >= 51 && code <= 67) || code == 80 || code == 81) return Icons.grain;
  return Icons.cloud_outlined;
}

/// 'Dữ liệu 10:00, 24/08/2026 · Nguồn: Open-Meteo'
String formatDataLine(DateTime? observedAt, String? source) {
  final String src = (source == null || source.isEmpty) ? LocaleKeys.mapDefaultSource : source;
  if (observedAt == null) return '${LocaleKeys.mapSource}: $src';
  String two(int v) => v.toString().padLeft(2, '0');
  final DateTime t = observedAt;
  final String time = '${two(t.hour)}:${two(t.minute)}, ${two(t.day)}/${two(t.month)}/${t.year}';
  return '${LocaleKeys.mapDataAt} $time · ${LocaleKeys.mapSource}: $src';
}

/// Dòng phụ của callout: '32°C · Độ ẩm 76%'.
String formatCalloutLine(WeatherMetricsModel? m) {
  if (m == null) return '--';
  final List<String> parts = [
    if (m.temp != null) formatTempUnit(m.temp),
    if (m.humidity != null) '${LocaleKeys.mapMetricHumidity} ${formatPercent(m.humidity)}',
  ];
  return parts.isEmpty ? '--' : parts.join(' · ');
}

/// Tìm mã tỉnh chứa điểm (dữ liệu gần đúng khi service1 không phản hồi,
/// như `findFeatureAt` của web). GeoJSON toạ độ [lon, lat].
String? findProvinceCodeAt(
  List<Map<String, dynamic>> features,
  double lat,
  double lon,
) {
  for (final Map<String, dynamic> f in features) {
    final Map<String, dynamic>? geometry = f['geometry'] as Map<String, dynamic>?;
    final Map<String, dynamic>? props = f['properties'] as Map<String, dynamic>?;
    if (geometry == null || props == null) continue;
    final List<dynamic> coords = geometry['coordinates'] as List<dynamic>? ?? const [];
    final bool inside = switch (geometry['type']) {
      'Polygon' => _inPolygon(coords, lat, lon),
      'MultiPolygon' => coords.any((poly) => _inPolygon(poly as List<dynamic>, lat, lon)),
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
