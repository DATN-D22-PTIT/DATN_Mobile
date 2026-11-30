import 'forecast_model.dart';

/// Các kiểu nền trời, tương ứng `WEATHER_SCENES` ở web (+ tuyết cho mobile).
enum WeatherSceneKind {
  sky,
  sunrise,
  sunset,
  fog,
  lightRain,
  heavyRain,
  thunderStorms,
  lightningStorms,
  snow,
}

/// Lượng mây trên nền: quang (gần như không mây), ít mây (thưa), nhiều mây.
enum CloudCover { clear, few, many }

class WeatherSceneSpec {
  final WeatherSceneKind kind;
  final bool night;

  /// Trời nhiều mây ban ngày: nền xám xanh thay cho nền trời quang.
  final bool cloudy;

  final CloudCover cover;

  const WeatherSceneSpec(
    this.kind, {
    this.night = false,
    this.cloudy = false,
    this.cover = CloudCover.many,
  });
}

/// Ưu tiên hiện tượng thời tiết trước màu trời theo giờ (giống `sceneForWeather` ở web).
WeatherSceneSpec sceneSpecOf(HourlyItemModel? current) {
  final bool night = !(current?.isDay ?? true);
  final int? hour = current?.time.hour;
  final bool day = !night;
  switch (current?.condition.code ?? '') {
    case 'THUNDERSTORM':
      return WeatherSceneSpec(WeatherSceneKind.thunderStorms, night: night);
    case 'RAIN':
      return WeatherSceneSpec(WeatherSceneKind.heavyRain, night: night);
    case 'DRIZZLE':
      return WeatherSceneSpec(WeatherSceneKind.lightRain,
          night: night, cover: CloudCover.few);
    case 'FOG':
      return WeatherSceneSpec(WeatherSceneKind.fog, night: night);
    case 'SNOW':
      return WeatherSceneSpec(WeatherSceneKind.snow, night: night);
  }
  final String code = current?.condition.code ?? '';
  final bool cloudy = code == 'OVERCAST';
  final CloudCover cover = cloudy
      ? CloudCover.many
      : code == 'CLEAR'
          ? CloudCover.clear
          : CloudCover.few;
  if (day && hour != null && hour >= 17 && hour < 19) {
    return WeatherSceneSpec(WeatherSceneKind.sunset,
        cover: cover == CloudCover.clear ? CloudCover.few : cover);
  }
  if (day && hour != null && hour >= 5 && hour < 8) {
    return WeatherSceneSpec(WeatherSceneKind.sunrise,
        cover: cover == CloudCover.clear ? CloudCover.few : cover);
  }
  return WeatherSceneSpec(WeatherSceneKind.sky,
      night: night, cloudy: cloudy, cover: cover);
}
