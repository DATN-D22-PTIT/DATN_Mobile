import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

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
        json['condition'] as Map<String, dynamic>? ?? {},
      ),
      isCurrent: json['isCurrent'] as bool? ?? false,
      isDay: json['isDay'] as bool? ?? true,
    );
  }
}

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
    final rawItems = json['items'] as List? ?? [];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    return HourlyForecastModel(
      locationId: json['locationId'] as String? ?? '',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(HourlyItemModel.fromJson)
          .toList(),
      warnings: (meta['warnings'] as List? ?? []).whereType<String>().toList(),
    );
  }
}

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
        json['condition'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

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
    final rawItems = json['items'] as List? ?? [];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    return DailyForecastModel(
      locationId: json['locationId'] as String? ?? '',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(DailyItemModel.fromJson)
          .toList(),
      warnings: (meta['warnings'] as List? ?? []).whereType<String>().toList(),
    );
  }
}

IconData weatherIconFor(ConditionModel condition, {bool isDay = true}) {
  switch (condition.code) {
    case 'CLEAR':
    case 'MAINLY_CLEAR':
      return isDay ? Icons.wb_sunny : Icons.nightlight_round;
    case 'PARTLY_CLOUDY':
      return isDay ? Icons.wb_cloudy : Icons.cloud;
    case 'OVERCAST':
    case 'FOG':
      return Icons.cloud;
    case 'SNOW':
      return Icons.ac_unit;
    case 'DRIZZLE':
      return Icons.grain;
    case 'RAIN':
      return Icons.umbrella;
    case 'THUNDERSTORM':
      return Icons.thunderstorm;
    default:
      return isDay ? Icons.wb_cloudy : Icons.cloud;
  }
}

String formatTemp(double? value) => value == null
    ? '--'
    : '${PersonalPreferences.instance.temperature(value).round()}${PersonalPreferences.instance.temperatureUnit}';

String formatHourLabel(HourlyItemModel item) {
  if (item.isCurrent) return LocaleKeys.now;
  final hour = item.time.hour.toString().padLeft(2, '0');
  return '$hour:00';
}

String formatDayLabel(DailyItemModel item, int index) {
  if (index == 0) return LocaleKeys.today;
  final weekdayIndex = item.date.weekday - 1;
  if (weekdayIndex < 0 || weekdayIndex >= LocaleKeys.weekdays.length) {
    return '';
  }
  return LocaleKeys.weekdays[weekdayIndex];
}

String formatWind(double? metersPerSecond) {
  if (metersPerSecond == null) return '--';
  return PersonalPreferences.instance
      .windFromMs(metersPerSecond)
      .round()
      .toString();
}

String formatHumidity(double? value) =>
    value == null ? '--' : '${value.round()}%';

String formatPressure(double? value) =>
    value == null ? '--' : value.round().toString();

String formatUv(double? value) =>
    value == null ? '--' : value.round().toString();

String formatPrecip(double? value) =>
    value == null ? '--' : '${value.round()}%';

String formatDetailHighLow(double? max, double? min) =>
    '${LocaleKeys.highLabel} ${formatTemp(max)} · ${LocaleKeys.lowLabel} ${formatTemp(min)}';

String formatUpdatedAt(DateTime time) {
  final String hour = time.hour.toString().padLeft(2, '0');
  final String minute = time.minute.toString().padLeft(2, '0');
  final String day = time.day.toString().padLeft(2, '0');
  final String month = time.month.toString().padLeft(2, '0');
  return '$hour:$minute, $day/$month';
}

String formatWindKmh(double? metersPerSecond) =>
    '${formatWind(metersPerSecond)} ${PersonalPreferences.instance.windLabel}';

String formatUvWithLevel(double? value) {
  if (value == null) return '--';
  final String level;
  if (value <= 2) {
    level = LocaleKeys.uvLevelLow;
  } else if (value <= 6) {
    level = LocaleKeys.uvLevelModerate;
  } else if (value <= 9) {
    level = LocaleKeys.uvLevelHigh;
  } else if (value <= 11) {
    level = LocaleKeys.uvLevelVeryHigh;
  } else {
    level = LocaleKeys.uvLevelExtreme;
  }
  return '${value.round()} ($level)';
}

enum WeatherPhase { dawn, day, dusk, night }

WeatherPhase weatherPhaseOf(HourlyItemModel? current) {
  if (current == null) return WeatherPhase.day;
  if (!current.isDay) return WeatherPhase.night;
  final int hour = current.time.hour;
  if (hour >= 5 && hour < 7) return WeatherPhase.dawn;
  if (hour >= 17 && hour < 19) return WeatherPhase.dusk;
  if (hour >= 7 && hour < 17) return WeatherPhase.day;
  return WeatherPhase.night;
}

List<Color> weatherGradientOf(WeatherPhase phase) {
  switch (phase) {
    case WeatherPhase.dawn:
      return [
        ColorApp.weatherDawnTop,
        ColorApp.weatherDawnMid,
        ColorApp.weatherDawnBottom,
      ];
    case WeatherPhase.dusk:
      return [
        ColorApp.weatherDuskTop,
        ColorApp.weatherDuskMid,
        ColorApp.weatherDuskBottom,
      ];
    case WeatherPhase.night:
      return [
        ColorApp.weatherNightTop,
        ColorApp.weatherNightMid,
        ColorApp.weatherNightBottom,
      ];
    case WeatherPhase.day:
      return [
        ColorApp.weatherGradientTop,
        ColorApp.weatherGradientMid,
        ColorApp.weatherGradientBottom,
      ];
  }
}

enum WeatherFamily { clear, cloudy, rain, thunder, fog, snow }

WeatherFamily weatherFamilyOf(String code) {
  switch (code) {
    case 'CLEAR':
    case 'MAINLY_CLEAR':
      return WeatherFamily.clear;
    case 'DRIZZLE':
    case 'RAIN':
      return WeatherFamily.rain;
    case 'THUNDERSTORM':
      return WeatherFamily.thunder;
    case 'FOG':
      return WeatherFamily.fog;
    case 'SNOW':
      return WeatherFamily.snow;
    case 'PARTLY_CLOUDY':
    case 'OVERCAST':
    default:
      return WeatherFamily.cloudy;
  }
}

List<Color> skyGradientOf(WeatherFamily family, bool isDay) {
  switch (family) {
    case WeatherFamily.cloudy:
      return isDay
          ? [
              ColorApp.weatherCloudyDayTop,
              ColorApp.weatherCloudyDayMid,
              ColorApp.weatherCloudyDayBottom,
            ]
          : [
              ColorApp.weatherCloudyNightTop,
              ColorApp.weatherCloudyNightMid,
              ColorApp.weatherCloudyNightBottom,
            ];
    case WeatherFamily.rain:
      return isDay
          ? [
              ColorApp.weatherRainDayTop,
              ColorApp.weatherRainDayMid,
              ColorApp.weatherRainDayBottom,
            ]
          : [
              ColorApp.weatherRainNightTop,
              ColorApp.weatherRainNightMid,
              ColorApp.weatherRainNightBottom,
            ];
    case WeatherFamily.thunder:
      return isDay
          ? [
              ColorApp.weatherThunderDayTop,
              ColorApp.weatherThunderDayMid,
              ColorApp.weatherThunderDayBottom,
            ]
          : [
              ColorApp.weatherThunderNightTop,
              ColorApp.weatherThunderNightMid,
              ColorApp.weatherThunderNightBottom,
            ];
    case WeatherFamily.fog:
      return isDay
          ? [
              ColorApp.weatherFogDayTop,
              ColorApp.weatherFogDayMid,
              ColorApp.weatherFogDayBottom,
            ]
          : [
              ColorApp.weatherFogNightTop,
              ColorApp.weatherFogNightMid,
              ColorApp.weatherFogNightBottom,
            ];
    case WeatherFamily.snow:
      return isDay
          ? [
              ColorApp.weatherSnowDayTop,
              ColorApp.weatherSnowDayMid,
              ColorApp.weatherSnowDayBottom,
            ]
          : [
              ColorApp.weatherSnowNightTop,
              ColorApp.weatherSnowNightMid,
              ColorApp.weatherSnowNightBottom,
            ];
    case WeatherFamily.clear:
      return weatherGradientOf(weatherPhaseOf(null));
  }
}

List<Color> weatherGradientFor(HourlyItemModel? current) {
  final WeatherFamily family = weatherFamilyOf(current?.condition.code ?? '');
  if (family == WeatherFamily.clear) {
    return weatherGradientOf(weatherPhaseOf(current));
  }
  return skyGradientOf(family, current?.isDay ?? true);
}
