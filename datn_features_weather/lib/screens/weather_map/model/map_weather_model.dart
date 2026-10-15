double? _toDouble(dynamic v) => v is num ? v.toDouble() : null;

DateTime? _toDate(dynamic v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// Giá trị một lớp tại một tỉnh (phần tử `values[]` của GET /map/weather).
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
    final List<dynamic> values = json['values'] as List<dynamic>? ?? const [];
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

/// Chỉ số thời tiết hiện tại (`metrics` của /map/weather/all, `weather` của
/// /geo/reverse). Gió km/h, mưa mm, áp suất hPa.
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

  /// Giá trị theo tên chỉ số của lớp (`metricField`).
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

  /// Bổ sung các chỉ số còn trống từ [other] (vd. địa điểm tìm kiếm thiếu
  /// "cảm giác như" thì lấy theo tỉnh chứa nó).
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

  /// Dựng chỉ số từ giá trị các lớp bản đồ (key lớp -> giá trị), dùng cho mức
  /// xã/phường: /map/weather?level=commune trả từng lớp riêng.
  factory WeatherMetricsModel.fromLayers(Map<String, LayerValueModel?> byLayer) {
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

/// GET /map/weather/all?level=province: chỉ số hiện tại của 34 tỉnh.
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

  static const AllWeatherModel empty = AllWeatherModel(byCode: {});

  factory AllWeatherModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> values = json['values'] as List<dynamic>? ?? const [];
    final Map<String, WeatherMetricsModel> byCode = {};
    for (final Map<String, dynamic> v
        in values.whereType<Map<String, dynamic>>()) {
      final String? code = v['code'] as String?;
      final Map<String, dynamic>? metrics = v['metrics'] as Map<String, dynamic>?;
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
