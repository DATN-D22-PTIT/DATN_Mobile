import 'package:datn_utilities/index.dart';

import 'map_weather_model.dart';

enum MapMetric {
  temp,
  humidity,
  wind,
  uv,
  pressure,
  rain;

  String get label => switch (this) {
        temp => LocaleKeys.mapMetricTemp,
        humidity => LocaleKeys.mapMetricHumidity,
        wind => LocaleKeys.mapMetricWind,
        uv => LocaleKeys.mapMetricUv,
        pressure => LocaleKeys.mapMetricPressure,
        rain => LocaleKeys.mapMetricRain
      };

  double? valueOf(WeatherMetricsModel m) => switch (this) {
        temp => m.temp,
        humidity => m.humidity,
        wind => m.windSpeed,
        uv => m.uvIndex,
        pressure => m.pressure,
        rain => m.precipitation,
      };

  String formatValue(double? value) => switch (this) {
        temp => formatTempUnit(value),
        humidity => formatPercent(value),
        wind => formatWindKmh(value),
        uv => formatUvLevel(value),
        pressure => formatPressureHpa(value),
        rain => formatPrecipMm(value),
      };
}
