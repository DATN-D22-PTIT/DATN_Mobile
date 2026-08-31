class WeatherModel {
  final String cityName;
  final double temperature;
  final double humidity;
  final double windSpeed;
  final String condition;
  final String description;

  const WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.description,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List? ?? [];
    final weather = weatherList.isNotEmpty ? weatherList[0] as Map<String, dynamic>? ?? {} : {};
    
    double temp = (main['temp'] as num? ?? 273.15).toDouble();
    if (temp > 100) {
      temp = temp - 273.15;
    }

    return WeatherModel(
      cityName: json['name'] as String? ?? 'Chưa rõ',
      temperature: temp,
      humidity: (main['humidity'] as num? ?? 0).toDouble(),
      windSpeed: (wind['speed'] as num? ?? 0).toDouble(),
      condition: weather['main'] as String? ?? 'Clear',
      description: weather['description'] as String? ?? 'bầu trời quang đãng',
    );
  }
}
