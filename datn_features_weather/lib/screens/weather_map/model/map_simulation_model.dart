import 'package:datn_utilities/index.dart';

import 'map_weather_model.dart';

/// Thông số sửa được khi mô phỏng What-if, theo thứ tự 6 ô trong bảng chi tiết.
/// Người dùng nhập số trực tiếp, chính xác tới [precision] (2 chữ số lẻ, như số backend trả);
/// [min]..[max] là khoảng hợp lệ.
enum SimulationParam {
  temp(min: -40, max: 60, steps: [0.1, 0.5, 1]),
  humidity(min: 0, max: 100, steps: [1, 5, 10]),
  wind(min: 0, max: 300, steps: [1, 5, 10]),
  uv(min: 0, max: 20, steps: [0.1, 0.5, 1]),
  pressure(min: 850, max: 1100, steps: [1, 5, 10]),
  rain(min: 0, max: 500, steps: [0.1, 1, 5]);

  static const double precision = 0.01;

  String get label => switch (this) {
        temp => LocaleKeys.mapMetricTemp,
        humidity => LocaleKeys.mapMetricHumidity,
        wind => LocaleKeys.mapMetricWind,
        uv => LocaleKeys.mapMetricUv,
        pressure => LocaleKeys.mapMetricPressure,
        rain => LocaleKeys.mapMetricRain
      };
  String get unit => switch (this) {
        temp => PersonalPreferences.instance.temperatureUnit,
        humidity => '%',
        wind => PersonalPreferences.instance.windLabel,
        uv => '',
        pressure => 'hPa',
        rain => 'mm'
      };
  final double min;
  final double max;

  /// Mức gợi ý cộng / trừ nhanh (tăng dần), hiện thành −lớn … −nhỏ, +nhỏ … +lớn.
  final List<double> steps;

  const SimulationParam({
    required this.min,
    required this.max,
    required this.steps,
  });

  List<double> get suggestedDeltas =>
      [for (final d in steps.reversed) -d, ...steps];

  /// Cộng [delta] vào [value], làm tròn 0,1 và giữ trong khoảng hợp lệ.
  double shift(double value, double delta) =>
      round(value + delta).clamp(min, max).toDouble();

  bool get allowsNegative => min < 0;

  double? baseOf(WeatherMetricsModel m) => switch (this) {
        temp => m.temp,
        humidity => m.humidity,
        wind => m.windSpeed,
        uv => m.uvIndex,
        pressure => m.pressure,
        rain => m.precipitation,
      };

  /// Đọc số người dùng nhập (chấp nhận cả `,` và `.`), làm tròn tới [precision];
  /// null khi không phải số hoặc nằm ngoài [min]..[max].
  double? parse(String input) {
    final double? v = double.tryParse(input.trim().replaceAll(',', '.'));
    if (v == null) return null;
    final double physical =
        this == temp && PersonalPreferences.instance.tempUnit == 'F'
            ? (v - 32) * 5 / 9
            : this == wind && PersonalPreferences.instance.windUnit == 'ms'
                ? v * 3.6
                : v;
    final double rounded = round(physical);
    return rounded < min || rounded > max ? null : rounded;
  }

  static double round(double v) => (v * 100).round() / 100;

  /// Số gọn tối đa 2 chữ số lẻ: 27 / 29.3 / 29.13.
  double displayNumber(double value) => this == temp
      ? PersonalPreferences.instance.temperature(value)
      : this == wind
          ? PersonalPreferences.instance.windFromKmh(value)
          : value;
  String formatInput(double value) => formatDecimal(displayNumber(value));
  String formatNumber(double value) => formatDecimal(value);

  /// "29.13°C", "68%", "13 km/h" (đơn vị chữ thì cách một khoảng như các ô hiện có).
  String withUnit(double value) {
    final bool isWord =
        unit.isNotEmpty && unit[0].toLowerCase() != unit[0].toUpperCase();
    final String sep = isWord ? ' ' : '';
    final display = this == temp
        ? PersonalPreferences.instance.temperature(value)
        : this == wind
            ? PersonalPreferences.instance.windFromKmh(value)
            : value;
    return '${formatNumber(display)}$sep$unit';
  }

  /// "+0.5", "−10" (không đơn vị, dùng cho nút gợi ý).
  String formatStep(double delta) {
    final String sign = delta > 0 ? '+' : (delta < 0 ? '−' : '');
    return '$sign${formatNumber(delta.abs())}';
  }

  String formatDelta(double delta) =>
      '${formatStep(this == temp && PersonalPreferences.instance.tempUnit == 'F' ? delta * 9 / 5 : this == wind ? PersonalPreferences.instance.windFromKmh(delta) : delta)}$unit';

  String formatValue(double? value) => switch (this) {
        temp => formatTempUnit(value),
        humidity => formatPercent(value),
        wind => formatWindKmh(value),
        uv => formatUvLevel(value),
        pressure => formatPressureHpa(value),
        rain => formatPrecipMm(value),
      };
}

/// Bản nháp mô phỏng của nơi đang chọn: số liệu gốc + các giá trị người dùng sửa.
class MapSimulationModel {
  /// Token của lựa chọn trên bản đồ lúc bắt đầu sửa; khác token hiện tại = hết hiệu lực.
  final int selectionToken;
  final WeatherMetricsModel base;
  final Map<SimulationParam, double> values;

  const MapSimulationModel({
    required this.selectionToken,
    required this.base,
    this.values = const {},
  });

  bool get hasChanges => values.isNotEmpty;

  bool isEdited(SimulationParam p) => values.containsKey(p);

  double? baseOf(SimulationParam p) => p.baseOf(base);

  double? valueOf(SimulationParam p) => values[p] ?? p.baseOf(base);

  /// Chênh lệch so với gốc, null khi chưa sửa.
  double? deltaOf(SimulationParam p) {
    final double? v = values[p];
    final double? b = p.baseOf(base);
    return v == null || b == null ? null : v - b;
  }

  /// Ghi giá trị đã kiểm tra hợp lệ (từ [SimulationParam.parse]); bằng gốc thì bỏ sửa.
  MapSimulationModel withValue(SimulationParam p, double value) {
    final double? b = p.baseOf(base);
    if (b == null) return this;
    final double v =
        SimulationParam.round(value).clamp(p.min, p.max).toDouble();
    final Map<SimulationParam, double> next = Map.of(values);
    if ((v - b).abs() < SimulationParam.precision / 2) {
      next.remove(p);
    } else {
      next[p] = v;
    }
    return MapSimulationModel(
        selectionToken: selectionToken, base: base, values: next);
  }

  MapSimulationModel cleared() =>
      MapSimulationModel(selectionToken: selectionToken, base: base);
}
