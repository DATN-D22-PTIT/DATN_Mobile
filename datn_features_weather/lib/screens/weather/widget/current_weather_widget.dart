import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/weather_model.dart';
import '../util/weather_util.dart';

/// Khối thông tin thời tiết hiện tại (thành phố, nhiệt độ, mô tả, cao/thấp).
class CurrentWeatherWidget extends StatelessWidget {
  final WeatherModel weather;

  const CurrentWeatherWidget({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    final current = weather.current;
    return Column(
      children: [
        const SizedBox(height: 16),
        Text(
          weather.location.name,
          style: OneUiText.weatherCity,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          formatTemp(current?.temperature),
          style: OneUiText.weatherTemperature,
        ),
        const SizedBox(height: 8),
        Text(
          current?.condition.description ?? '',
          style: OneUiText.weatherCondition,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          'H:${formatTemp(weather.tempMax)}   L:${formatTemp(weather.tempMin)}',
          style: OneUiText.weatherHighLow,
        ),
      ],
    );
  }
}
