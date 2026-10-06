import 'forecast_model.dart';
import 'location_model.dart';

/// Model tổng hợp phục vụ UI màn Dự báo.
class WeatherModel {
  final LocationModel location;
  final HourlyItemModel? current;
  final List<HourlyItemModel> hourly;
  final List<DailyItemModel> daily;
  final List<String> warnings;

  const WeatherModel({
    required this.location,
    required this.hourly,
    required this.daily,
    this.current,
    this.warnings = const [],
  });

  factory WeatherModel.fromResponses({
    required LocationModel location,
    required HourlyForecastModel hourly,
    required DailyForecastModel daily,
  }) {
    final items = hourly.items;
    final HourlyItemModel? current = items.isEmpty
        ? null
        : items.firstWhere(
            (item) => item.isCurrent,
            orElse: () => items.first,
          );
    return WeatherModel(
      location: location,
      current: current,
      hourly: items,
      daily: daily.items,
      warnings: [...hourly.warnings, ...daily.warnings],
    );
  }

  bool get hasData => current != null || hourly.isNotEmpty;

  bool get isNoData => warnings.contains('NO_DATA');

  double? get tempMax =>
      daily.isNotEmpty ? daily.first.tempMax : current?.temperature;

  double? get tempMin =>
      daily.isNotEmpty ? daily.first.tempMin : current?.temperature;

  List<HourlyItemModel> get visibleHourly => hourly.take(6).toList();

  List<DailyItemModel> get visibleDaily => daily.take(3).toList();
}
