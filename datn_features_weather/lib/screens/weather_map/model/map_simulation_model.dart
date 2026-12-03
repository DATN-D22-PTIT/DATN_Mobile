import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import 'map_weather_model.dart';

/// Sáu ô mô phỏng trong bảng chi tiết, khớp 6 tham số của simulation-service
/// (GET /simulation/params). Backend không có UV nên ô thứ 4 là Mây.
enum SimulationParam {
  temp('temperature', Icons.thermostat, ColorApp.mapIconBlue),
  humidity('humidity', Icons.water_drop_outlined, ColorApp.mapAccent),
  wind('windSpeed', Icons.air, ColorApp.mapTextMuted),
  cloud('cloudCover', Icons.cloud_outlined, ColorApp.mapTextMuted),
  pressure('pressure', Icons.speed, ColorApp.mapTextMuted),
  rain('precipitation', Icons.grain, ColorApp.mapIconBlue);

  /// Khoá tham số ở backend (adjustedParams).
  final String key;
  final IconData icon;
  final Color color;

  const SimulationParam(this.key, this.icon, this.color);

  String get label => switch (this) {
        temp => LocaleKeys.mapMetricTemp,
        humidity => LocaleKeys.mapMetricHumidity,
        wind => LocaleKeys.mapMetricWind,
        cloud => LocaleKeys.mapMetricCloud,
        pressure => LocaleKeys.mapMetricPressure,
        rain => LocaleKeys.mapMetricRain,
      };

  /// Giá trị hiện tại trong số liệu bản đồ (gió km/h như bảng chi tiết).
  double? baseOf(WeatherMetricsModel m) => switch (this) {
        temp => m.temp,
        humidity => m.humidity,
        wind => m.windSpeed,
        cloud => m.cloudCover,
        pressure => m.pressure,
        rain => m.precipitation,
      };

  /// Giá trị trong kết quả mô phỏng (gió m/s -> km/h cho thống nhất với bản đồ).
  double? resultOf(SimulationMetrics m) => switch (this) {
        temp => m.temp,
        humidity => m.humidity,
        wind => m.windSpeed == null ? null : m.windSpeed! * 3.6,
        cloud => m.cloudCover,
        pressure => m.pressure,
        rain => m.precipitation,
      };

  String formatValue(double? v) => switch (this) {
        temp => formatTempUnit(v),
        humidity || cloud => formatPercent(v),
        wind => formatWindKmh(v),
        pressure => formatPressureHpa(v),
        rain => formatPrecipMm(v),
      };

  /// Chênh lệch dự đoán so với gốc theo đơn vị người dùng: "+1.2°C", "-5%".
  String formatDiff(double diff) {
    final PersonalPreferences pref = PersonalPreferences.instance;
    final double v = switch (this) {
      temp => pref.temperature(diff) - pref.temperature(0),
      wind => pref.windFromKmh(diff),
      _ => diff,
    };
    final String unit = switch (this) {
      temp => pref.temperatureUnit,
      humidity || cloud => '%',
      wind => ' ${pref.windLabel}',
      pressure => ' hPa',
      rain => ' mm',
    };
    final String n = formatDecimal(v);
    return '${v > 0 ? '+' : ''}$n$unit';
  }

  /// Giá trị sau khi áp mức chỉnh (DELTA cộng thêm, PERCENT nhân theo %),
  /// kẹp trong khoảng vật lý hợp lý.
  double? applied(double? base, SimulationParamSpec spec, double adjust) {
    if (base == null) return null;
    final double v = spec.isPercent ? base * (1 + adjust / 100) : base + adjust;
    return switch (this) {
      humidity || cloud => v.clamp(0, 100).toDouble(),
      wind || rain => v < 0 ? 0 : v,
      _ => v,
    };
  }

  static SimulationParam? byKey(String key) {
    for (final SimulationParam p in values) {
      if (p.key == key) return p;
    }
    return null;
  }
}

/// Khoảng chỉnh của một tham số (GET /simulation/params).
class SimulationParamSpec {
  final String key;
  final String unit;
  final String kind;
  final double min;
  final double max;
  final double step;

  const SimulationParamSpec({
    required this.key,
    required this.unit,
    required this.kind,
    required this.min,
    required this.max,
    required this.step,
  });

  bool get isPercent => kind == 'PERCENT';

  /// Số lẻ theo bước (0.5 -> 1 chữ số, 1 / 5 -> 0).
  int get decimals => step % 1 == 0 ? 0 : 1;

  bool contains(double v) => v >= min - 1e-9 && v <= max + 1e-9;

  double clamp(double v) => v.clamp(min, max).toDouble();

  /// Làm tròn theo bước rồi kẹp trong khoảng.
  double snap(double v) => clamp((v / step).roundToDouble() * step);

  /// Gợi ý cộng / trừ nhanh: ±1, ±2, ±5 bước.
  List<double> get quickSteps =>
      [-5 * step, -2 * step, -step, step, 2 * step, 5 * step];

  String format(double v) {
    final String n = v.toStringAsFixed(decimals);
    return n == '-0' || n == '-0.0' ? n.substring(1) : n;
  }

  /// "+2 °C", "-10 %", "0".
  String formatAdjust(double v) {
    if (v.abs() < 1e-9) return '0';
    final String sign = v > 0 ? '+' : '';
    return '$sign${format(v)} $unit';
  }

  static SimulationParamSpec? tryParse(Object? json) {
    if (json is! Map) return null;
    final Object? key = json['key'];
    if (key is! String) return null;
    double read(String k, double fallback) =>
        (json[k] as num?)?.toDouble() ?? fallback;
    final double step = read('step', 1);
    return SimulationParamSpec(
      key: key,
      unit: json['unit'] as String? ?? '',
      kind: json['kind'] as String? ?? 'DELTA',
      min: read('min', -10),
      max: read('max', 10),
      step: step <= 0 ? 1 : step,
    );
  }

  /// Mặc định khớp app.simulation.params của backend, dùng khi chưa tải được.
  static const Map<String, SimulationParamSpec> defaults = {
    'temperature': SimulationParamSpec(
        key: 'temperature',
        unit: '°C',
        kind: 'DELTA',
        min: -10,
        max: 10,
        step: 0.5),
    'humidity': SimulationParamSpec(
        key: 'humidity', unit: '%', kind: 'DELTA', min: -30, max: 30, step: 1),
    'precipitation': SimulationParamSpec(
        key: 'precipitation',
        unit: '%',
        kind: 'PERCENT',
        min: -100,
        max: 200,
        step: 5),
    'windSpeed': SimulationParamSpec(
        key: 'windSpeed',
        unit: '%',
        kind: 'PERCENT',
        min: -100,
        max: 200,
        step: 5),
    'pressure': SimulationParamSpec(
        key: 'pressure',
        unit: 'hPa',
        kind: 'DELTA',
        min: -20,
        max: 20,
        step: 0.5),
    'cloudCover': SimulationParamSpec(
        key: 'cloudCover',
        unit: '%',
        kind: 'DELTA',
        min: -50,
        max: 50,
        step: 1),
  };
}

/// Bản nháp mô phỏng của nơi đang chọn: số liệu gốc + mức chỉnh từng tham số.
/// Gắn với token của selection: chọn nơi khác thì bản nháp hết hiệu lực.
class MapSimulationModel {
  final int selectionToken;
  final String regionCode;
  final String placeName;
  final WeatherMetricsModel base;
  final Map<SimulationParam, double> adjust;

  const MapSimulationModel({
    required this.selectionToken,
    required this.regionCode,
    required this.placeName,
    required this.base,
    this.adjust = const {},
  });

  bool get hasChanges => adjust.isNotEmpty;

  double adjustOf(SimulationParam p) => adjust[p] ?? 0;

  MapSimulationModel withAdjust(SimulationParam p, double value) {
    final Map<SimulationParam, double> next = Map.of(adjust);
    if (value.abs() < 1e-9) {
      next.remove(p);
    } else {
      next[p] = value;
    }
    return MapSimulationModel(
      selectionToken: selectionToken,
      regionCode: regionCode,
      placeName: placeName,
      base: base,
      adjust: next,
    );
  }

  MapSimulationModel cleared() => MapSimulationModel(
        selectionToken: selectionToken,
        regionCode: regionCode,
        placeName: placeName,
        base: base,
      );

  Map<String, double> toAdjustedParams() => {
        for (final MapEntry<SimulationParam, double> e in adjust.entries)
          e.key.key: e.value,
      };
}

/// Lý do chưa chạy được (GET /simulation/availability).
class SimulationAvailability {
  final bool available;
  final String? reason;
  final String? modelLabel;

  const SimulationAvailability(
      {required this.available, this.reason, this.modelLabel});

  factory SimulationAvailability.fromJson(Map<String, dynamic> json) {
    final Object? m = json['model'];
    String? label;
    if (m is Map) {
      label = [m['name'], m['version']].whereType<String>().join(' ');
      if (label.isEmpty) label = null;
    }
    return SimulationAvailability(
      available: json['available'] == true,
      reason: json['reason'] as String?,
      modelLabel: label,
    );
  }

  String get message => switch (reason) {
        'NO_MODEL' => LocaleKeys.mapSimNoModel,
        'ENGINE_DOWN' => LocaleKeys.mapSimEngineDown,
        'MODEL_NOT_LOADED' =>
          LocaleKeys.mapSimModelNotLoaded(modelLabel ?? '-'),
        _ => LocaleKeys.mapSimUnavailable,
      };
}

/// Phiên mô phỏng (GET /simulation/sessions/{id}).
class SimulationSessionModel {
  final String id;
  final String status;
  final int progress;
  final String? errorMessage;
  final List<String> regionCodes;

  const SimulationSessionModel({
    required this.id,
    required this.status,
    this.progress = 0,
    this.errorMessage,
    this.regionCodes = const [],
  });

  bool get isQueued => status == 'QUEUED';
  bool get isActive => status == 'QUEUED' || status == 'RUNNING';
  bool get isCompleted => status == 'COMPLETED';
  bool get isFailed => status == 'FAILED' || status == 'CANCELLED';

  factory SimulationSessionModel.fromJson(Map<String, dynamic> json) =>
      SimulationSessionModel(
        id: json['id'] as String? ?? '',
        status: json['status'] as String? ?? 'QUEUED',
        progress: ((json['progress'] as num?)?.toInt() ?? 0).clamp(0, 100),
        errorMessage: json['errorMessage'] as String?,
        regionCodes: [
          for (final Object? e in (json['regionCodes'] as List?) ?? const [])
            if (e is String) e,
        ],
      );
}

/// Sáu chỉ số một giờ của simulation-service (°C, %, mm/h, m/s, hPa, %).
class SimulationMetrics {
  final double? temp;
  final double? humidity;
  final double? precipitation;
  final double? windSpeed;
  final double? windDirection;
  final double? pressure;
  final double? cloudCover;

  const SimulationMetrics({
    this.temp,
    this.humidity,
    this.precipitation,
    this.windSpeed,
    this.windDirection,
    this.pressure,
    this.cloudCover,
  });

  static SimulationMetrics fromJson(Object? json) {
    if (json is! Map) return const SimulationMetrics();
    double? n(String k) => (json[k] as num?)?.toDouble();
    return SimulationMetrics(
      temp: n('temp'),
      humidity: n('humidity'),
      precipitation: n('precipitation'),
      windSpeed: n('windSpeed'),
      windDirection: n('windDirection'),
      pressure: n('pressure'),
      cloudCover: n('cloudCover'),
    );
  }

  /// Giá trị theo trường của lớp bản đồ (MapLayerModel.metricField), cùng đơn
  /// vị với lớp bản đồ (gió km/h). Lớp không có trong mô phỏng -> null.
  double? byLayerField(String field) => switch (field) {
        'temp' => temp,
        'humidity' => humidity,
        'precipitation' => precipitation,
        'windSpeed' => windSpeed == null ? null : windSpeed! * 3.6,
        'pressure' => pressure,
        'cloudCover' => cloudCover,
        _ => null,
      };
}

class SimulationHourModel {
  final DateTime time;
  final SimulationMetrics baseline;
  final SimulationMetrics predicted;

  const SimulationHourModel(
      {required this.time, required this.baseline, required this.predicted});
}

/// Kết quả theo giờ của tỉnh đang mô phỏng (GET /sessions/{id}/results/{code}).
class SimulationSeriesModel {
  final String regionCode;
  final String? regionName;
  final List<SimulationHourModel> hours;

  const SimulationSeriesModel(
      {required this.regionCode, this.regionName, this.hours = const []});

  factory SimulationSeriesModel.fromJson(Map<String, dynamic> json) {
    final List<SimulationHourModel> hours = [];
    for (final Object? h in (json['hours'] as List?) ?? const []) {
      if (h is! Map) continue;
      final DateTime? t = DateTime.tryParse('${h['time']}');
      if (t == null) continue;
      hours.add(SimulationHourModel(
        time: t.toLocal(),
        baseline: SimulationMetrics.fromJson(h['baseline']),
        predicted: SimulationMetrics.fromJson(h['predicted']),
      ));
    }
    hours.sort((a, b) => a.time.compareTo(b.time));
    return SimulationSeriesModel(
      regionCode: json['regionCode'] as String? ?? '',
      regionName: json['regionName'] as String?,
      hours: hours,
    );
  }
}

/// Giai đoạn mô phỏng hiển thị ở bảng chi tiết.
enum SimulationPhase { editing, checking, running, failed, result }
