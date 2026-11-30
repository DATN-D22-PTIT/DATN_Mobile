import 'package:datn_utilities/index.dart';

double? _toDouble(dynamic v) => v is num ? v.toDouble() : null;

DateTime? _toDate(dynamic v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

class LayerValueModel {
  final String code;
  final double? value;
  final double? windDirection;
  final double? probability;
  final double? lat;
  final double? lon;

  const LayerValueModel({
    required this.code,
    this.value,
    this.windDirection,
    this.probability,
    this.lat,
    this.lon,
  });

  factory LayerValueModel.fromJson(Map<String, dynamic> json) {
    return LayerValueModel(
      code: json['code'] as String? ?? '',
      value: _toDouble(json['value']),
      windDirection: _toDouble(json['windDirection']),
      probability: _toDouble(json['probability']),
      lat: _toDouble(json['lat']),
      lon: _toDouble(json['lon']),
    );
  }
}

/// GET /map/weather?layer=&level=province.
class LayerValuesModel {
  final String layer;
  final String? unit;
  final DateTime? observedAt;
  final bool stale;
  final String? source;
  final Map<String, LayerValueModel> byCode;

  const LayerValuesModel({
    required this.layer,
    required this.byCode,
    this.unit,
    this.observedAt,
    this.stale = false,
    this.source,
  });

  factory LayerValuesModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> values = json['values'] as List<dynamic>? ?? [];
    return LayerValuesModel(
      layer: json['layer'] as String? ?? '',
      unit: json['unit'] as String?,
      observedAt: _toDate(json['observedAt']),
      stale: json['stale'] as bool? ?? false,
      source: json['source'] as String?,
      byCode: {
        for (final LayerValueModel v in values
            .whereType<Map<String, dynamic>>()
            .map(LayerValueModel.fromJson))
          v.code: v,
      },
    );
  }
}

class WeatherMetricsModel {
  final double? temp;
  final double? feelsLike;
  final double? humidity;
  final double? cloudCover;
  final double? windSpeed;
  final double? windDirection;
  final double? windGusts;
  final double? precipitation;
  final double? precipitationProbability;
  final int? weatherCode;
  final bool? isDay;
  final double? pressure;
  final double? uvIndex;

  const WeatherMetricsModel({
    this.temp,
    this.feelsLike,
    this.humidity,
    this.cloudCover,
    this.windSpeed,
    this.windDirection,
    this.windGusts,
    this.precipitation,
    this.precipitationProbability,
    this.weatherCode,
    this.isDay,
    this.pressure,
    this.uvIndex,
  });

  factory WeatherMetricsModel.fromJson(Map<String, dynamic> json) {
    return WeatherMetricsModel(
      temp: _toDouble(json['temp']),
      feelsLike: _toDouble(json['feelsLike']),
      humidity: _toDouble(json['humidity']),
      cloudCover: _toDouble(json['cloudCover']),
      windSpeed: _toDouble(json['windSpeed']),
      windDirection: _toDouble(json['windDirection']),
      windGusts: _toDouble(json['windGusts']),
      precipitation: _toDouble(json['precipitation']),
      precipitationProbability: _toDouble(json['precipitationProbability']),
      weatherCode: (json['weatherCode'] as num?)?.toInt(),
      isDay: json['isDay'] as bool?,
      pressure: _toDouble(json['pressure']),
      uvIndex: _toDouble(json['uvIndex']),
    );
  }

  double? valueOf(String field) {
    switch (field) {
      case 'temp':
        return temp;
      case 'feelsLike':
        return feelsLike;
      case 'humidity':
        return humidity;
      case 'cloudCover':
        return cloudCover;
      case 'windSpeed':
        return windSpeed;
      case 'windGusts':
        return windGusts;
      case 'precipitation':
        return precipitation;
      case 'pressure':
        return pressure;
      case 'uvIndex':
        return uvIndex;
      default:
        return null;
    }
  }

  WeatherMetricsModel mergeMissing(WeatherMetricsModel? other) {
    if (other == null) return this;
    return WeatherMetricsModel(
      temp: temp ?? other.temp,
      feelsLike: feelsLike ?? other.feelsLike,
      humidity: humidity ?? other.humidity,
      cloudCover: cloudCover ?? other.cloudCover,
      windSpeed: windSpeed ?? other.windSpeed,
      windDirection: windDirection ?? other.windDirection,
      windGusts: windGusts ?? other.windGusts,
      precipitation: precipitation ?? other.precipitation,
      precipitationProbability:
          precipitationProbability ?? other.precipitationProbability,
      weatherCode: weatherCode ?? other.weatherCode,
      isDay: isDay ?? other.isDay,
      pressure: pressure ?? other.pressure,
      uvIndex: uvIndex ?? other.uvIndex,
    );
  }

  factory WeatherMetricsModel.fromLayers(
      Map<String, LayerValueModel?> byLayer) {
    return WeatherMetricsModel(
      temp: byLayer['temp']?.value,
      feelsLike: byLayer['feelsLike']?.value,
      humidity: byLayer['humidity']?.value,
      cloudCover: byLayer['cloud']?.value,
      windSpeed: byLayer['wind']?.value,
      windDirection: byLayer['wind']?.windDirection,
      precipitation: byLayer['rain']?.value,
      precipitationProbability: byLayer['rain']?.probability,
      pressure: byLayer['pressure']?.value,
      uvIndex: byLayer['uv']?.value,
    );
  }

  bool get isEmpty =>
      temp == null &&
      feelsLike == null &&
      humidity == null &&
      cloudCover == null &&
      windSpeed == null &&
      precipitation == null &&
      pressure == null &&
      uvIndex == null &&
      weatherCode == null;

  WeatherMetricsModel withExtra({double? pressure, double? uvIndex}) {
    return mergeMissing(
      WeatherMetricsModel(pressure: pressure, uvIndex: uvIndex),
    );
  }
}

/// GET /map/weather/all?level=province
class AllWeatherModel {
  final DateTime? observedAt;
  final bool stale;
  final String? source;
  final Map<String, WeatherMetricsModel> byCode;

  const AllWeatherModel({
    required this.byCode,
    this.observedAt,
    this.stale = false,
    this.source,
  });

  static AllWeatherModel empty = const AllWeatherModel(byCode: {});

  factory AllWeatherModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> values = json['values'] as List<dynamic>? ?? [];
    final Map<String, WeatherMetricsModel> byCode = {};
    for (final Map<String, dynamic> v
        in values.whereType<Map<String, dynamic>>()) {
      final String? code = v['code'] as String?;
      final Map<String, dynamic>? metrics =
          v['metrics'] as Map<String, dynamic>?;
      if (code == null || metrics == null) continue;
      byCode[code] = WeatherMetricsModel.fromJson(metrics);
    }
    return AllWeatherModel(
      observedAt: _toDate(json['observedAt']),
      stale: json['stale'] as bool? ?? false,
      source: json['source'] as String?,
      byCode: byCode,
    );
  }
}

/// Số liệu giữ đúng giá trị backend trả: tối đa 2 chữ số lẻ, bỏ số 0 thừa
/// (27.00 -> "27", 2.80 -> "2.8", 29.134 -> "29.13").
String formatDecimal(double value) {
  final String trimmed =
      value.toStringAsFixed(2).replaceFirst(_trailingZeros, '');
  return trimmed == '-0' ? '0' : trimmed;
}

final RegExp _trailingZeros = RegExp(r'\.?0+$');

String formatTempUnit(double? celsius) => celsius == null
    ? '--'
    : '${formatDecimal(PersonalPreferences.instance.temperature(celsius))}${PersonalPreferences.instance.temperatureUnit}';

String formatTempDegree(double? celsius) => celsius == null
    ? '--'
    : '${formatDecimal(PersonalPreferences.instance.temperature(celsius))}${PersonalPreferences.instance.temperatureUnit}';

String formatPercent(double? value) =>
    value == null ? '--' : '${formatDecimal(value)}%';

String formatWindKmh(double? kmh) => kmh == null
    ? '--'
    : '${formatDecimal(PersonalPreferences.instance.windFromKmh(kmh))} ${PersonalPreferences.instance.windLabel}';

String formatPressureHpa(double? hpa) =>
    hpa == null ? '--' : '${formatDecimal(hpa)} hPa';

String formatPrecipMm(double? mm) =>
    mm == null ? '--' : '${formatDecimal(mm)} mm';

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
  return '${formatDecimal(uv)} ($level)';
}

String? windDirectionShort(double? degrees) {
  if (degrees == null) return null;
  final int index = ((((degrees % 360) + 360) % 360) / 45).round() % 8;
  return LocaleKeys.windDirectionsShort[index];
}

String windLabel(double? degrees) {
  final String? dir = windDirectionShort(degrees);
  return dir == null
      ? LocaleKeys.mapMetricWind
      : '${LocaleKeys.mapMetricWind} ($dir)';
}

String describeWeatherCode(int? code, {bool? isDay}) {
  if (code == null) return LocaleKeys.wmoUnknown;
  if (code == 0 && (isDay ?? true)) return LocaleKeys.wmoClearDay;
  return LocaleKeys.wmo[code] ?? LocaleKeys.wmoUnknown;
}

int? approxWeatherCode({double? rain, double? cloud}) {
  if (rain != null && rain >= 7.6) return 65;
  if (rain != null && rain >= 2.5) return 63;
  if (rain != null && rain >= 0.2) return 61;
  if (cloud == null) return rain == null ? null : 0;
  if (cloud >= 85) return 3;
  if (cloud >= 40) return 2;
  if (cloud >= 10) return 1;
  return 0;
}

String formatDataLine(DateTime? observedAt, String? source,
    {DateTime? forecastAt}) {
  if (forecastAt != null) {
    final String src = (source == null || source.isEmpty)
        ? LocaleKeys.mapDefaultSource
        : source;
    return '${LocaleKeys.mapForecastAt} ${formatDayTime(forecastAt)} · ${LocaleKeys.mapSource}: $src';
  }
  return _formatObserved(observedAt, source);
}

String formatDayTime(DateTime t) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.hour)}:${two(t.minute)}, ${two(t.day)}/${two(t.month)}/${t.year}';
}

String formatHour(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:00';

String _formatObserved(DateTime? observedAt, String? source) {
  final String src =
      (source == null || source.isEmpty) ? LocaleKeys.mapDefaultSource : source;
  if (observedAt == null) return '${LocaleKeys.mapSource}: $src';
  return '${LocaleKeys.mapDataAt} ${formatDayTime(observedAt)} · ${LocaleKeys.mapSource}: $src';
}

String formatCalloutLine(WeatherMetricsModel? m) {
  if (m == null) return '--';
  final List<String> parts = [
    if (m.temp != null) formatTempUnit(m.temp),
    if (m.humidity != null)
      '${LocaleKeys.mapMetricHumidity} ${formatPercent(m.humidity)}',
  ];
  return parts.isEmpty ? '--' : parts.join(' · ');
}

Duration mapPlayTick = const Duration(milliseconds: 50);
