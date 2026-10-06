import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';

/// Ánh xạ nhóm thời tiết từ backend sang icon Material.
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

/// Nhiệt độ dạng `32°`, `--` nếu thiếu dữ liệu.
String formatTemp(double? value) => value == null ? '--' : '${value.round()}°';

/// Nhãn giờ cho khối dự báo theo giờ.
String formatHourLabel(HourlyItemModel item) {
  if (item.isCurrent) return LocaleKeys.now;
  final hour = item.time.hour.toString().padLeft(2, '0');
  return '$hour:00';
}

/// Nhãn ngày cho khối dự báo nhiều ngày.
String formatDayLabel(DailyItemModel item, int index) {
  if (index == 0) return LocaleKeys.today;
  final weekdayIndex = item.date.weekday - 1;
  if (weekdayIndex < 0 || weekdayIndex >= LocaleKeys.weekdays.length) {
    return '';
  }
  return LocaleKeys.weekdays[weekdayIndex];
}

/// Gió: backend trả m/s, UI hiển thị km/h.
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
