import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';

IconData weatherIconFor(ConditionModel condition, {bool isDay = true}) {  switch (condition.code) {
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

String formatTemp(double? value) => value == null ? '--' : '${value.round()}°';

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
  return (metersPerSecond * 3.6).round().toString();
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
    '${formatWind(metersPerSecond)} km/h';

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
      return const [
        ColorApp.weatherDawnTop,
        ColorApp.weatherDawnMid,
        ColorApp.weatherDawnBottom,
      ];
    case WeatherPhase.dusk:
      return const [
        ColorApp.weatherDuskTop,
        ColorApp.weatherDuskMid,
        ColorApp.weatherDuskBottom,
      ];
    case WeatherPhase.night:
      return const [
        ColorApp.weatherNightTop,
        ColorApp.weatherNightMid,
        ColorApp.weatherNightBottom,
      ];
    case WeatherPhase.day:
      return const [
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
          ? const [
              ColorApp.weatherCloudyDayTop,
              ColorApp.weatherCloudyDayMid,
              ColorApp.weatherCloudyDayBottom,
            ]
          : const [
              ColorApp.weatherCloudyNightTop,
              ColorApp.weatherCloudyNightMid,
              ColorApp.weatherCloudyNightBottom,
            ];
    case WeatherFamily.rain:
      return isDay
          ? const [
              ColorApp.weatherRainDayTop,
              ColorApp.weatherRainDayMid,
              ColorApp.weatherRainDayBottom,
            ]
          : const [
              ColorApp.weatherRainNightTop,
              ColorApp.weatherRainNightMid,
              ColorApp.weatherRainNightBottom,
            ];
    case WeatherFamily.thunder:
      return isDay
          ? const [
              ColorApp.weatherThunderDayTop,
              ColorApp.weatherThunderDayMid,
              ColorApp.weatherThunderDayBottom,
            ]
          : const [
              ColorApp.weatherThunderNightTop,
              ColorApp.weatherThunderNightMid,
              ColorApp.weatherThunderNightBottom,
            ];
    case WeatherFamily.fog:
      return isDay
          ? const [
              ColorApp.weatherFogDayTop,
              ColorApp.weatherFogDayMid,
              ColorApp.weatherFogDayBottom,
            ]
          : const [
              ColorApp.weatherFogNightTop,
              ColorApp.weatherFogNightMid,
              ColorApp.weatherFogNightBottom,
            ];
    case WeatherFamily.snow:
      return isDay
          ? const [
              ColorApp.weatherSnowDayTop,
              ColorApp.weatherSnowDayMid,
              ColorApp.weatherSnowDayBottom,
            ]
          : const [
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
