/// Trạng thái thời tiết đã chuẩn hóa từ service2.
class ConditionModel {
  final String code;
  final String description;
  final String? icon;

  const ConditionModel({
    required this.code,
    required this.description,
    this.icon,
  });

  factory ConditionModel.fromJson(Map<String, dynamic> json) {
    return ConditionModel(
      code: json['code'] as String? ?? '',
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String?,
    );
  }
}

/// Một mốc dự báo theo giờ (UC2.3).
class HourlyItemModel {
  final DateTime time;
  final double? temperature;
  final double? feelsLike;
  final double? humidity;
  final double? windSpeed;
  final double? pressure;
  final double? uvIndex;
  final double? visibility;
  final double? precipitationProbability;
  final ConditionModel condition;
  final bool isCurrent;
  final bool isDay;

  const HourlyItemModel({
    required this.time,
    required this.condition,
    this.temperature,
    this.feelsLike,
    this.humidity,
    this.windSpeed,
    this.pressure,
    this.uvIndex,
    this.visibility,
    this.precipitationProbability,
    this.isCurrent = false,
    this.isDay = true,
  });

  factory HourlyItemModel.fromJson(Map<String, dynamic> json) {
    return HourlyItemModel(
      time: DateTime.tryParse(json['time'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      temperature: (json['temperature'] as num?)?.toDouble(),
      feelsLike: (json['feelsLike'] as num?)?.toDouble(),
      humidity: (json['humidity'] as num?)?.toDouble(),
      windSpeed: (json['windSpeed'] as num?)?.toDouble(),
      pressure: (json['pressure'] as num?)?.toDouble(),
      uvIndex: (json['uvIndex'] as num?)?.toDouble(),
      visibility: (json['visibility'] as num?)?.toDouble(),
      precipitationProbability:
          (json['precipitationProbability'] as num?)?.toDouble(),
      condition: ConditionModel.fromJson(
        json['condition'] as Map<String, dynamic>? ?? const {},
      ),
      isCurrent: json['isCurrent'] as bool? ?? false,
      isDay: json['isDay'] as bool? ?? true,
    );
  }
}

/// Kết quả dự báo theo giờ.
class HourlyForecastModel {
  final String locationId;
  final List<HourlyItemModel> items;
  final List<String> warnings;

  const HourlyForecastModel({
    required this.locationId,
    required this.items,
    this.warnings = const [],
  });

  factory HourlyForecastModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List? ?? const [];
    final meta = json['meta'] as Map<String, dynamic>? ?? const {};
    return HourlyForecastModel(
      locationId: json['locationId'] as String? ?? '',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(HourlyItemModel.fromJson)
          .toList(),
      warnings:
          (meta['warnings'] as List? ?? const []).whereType<String>().toList(),
    );
  }
}

/// Một ngày dự báo (UC2.4).
class DailyItemModel {
  final DateTime date;
  final double? tempMax;
  final double? tempMin;
  final double? precipitationProbability;
  final double? humidityAvg;
  final double? windSpeedAvg;
  final ConditionModel condition;

  const DailyItemModel({
    required this.date,
    required this.condition,
    this.tempMax,
    this.tempMin,
    this.precipitationProbability,
    this.humidityAvg,
    this.windSpeedAvg,
  });

  factory DailyItemModel.fromJson(Map<String, dynamic> json) {
    return DailyItemModel(
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      tempMax: (json['tempMax'] as num?)?.toDouble(),
      tempMin: (json['tempMin'] as num?)?.toDouble(),
      precipitationProbability:
          (json['precipitationProbability'] as num?)?.toDouble(),
      humidityAvg: (json['humidityAvg'] as num?)?.toDouble(),
      windSpeedAvg: (json['windSpeedAvg'] as num?)?.toDouble(),
      condition: ConditionModel.fromJson(
        json['condition'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

/// Kết quả dự báo nhiều ngày.
class DailyForecastModel {
  final String locationId;
  final List<DailyItemModel> items;
  final List<String> warnings;

  const DailyForecastModel({
    required this.locationId,
    required this.items,
    this.warnings = const [],
  });

  factory DailyForecastModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List? ?? const [];
    final meta = json['meta'] as Map<String, dynamic>? ?? const {};
    return DailyForecastModel(
      locationId: json['locationId'] as String? ?? '',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(DailyItemModel.fromJson)
          .toList(),
      warnings:
          (meta['warnings'] as List? ?? const []).whereType<String>().toList(),
    );
  }
}
