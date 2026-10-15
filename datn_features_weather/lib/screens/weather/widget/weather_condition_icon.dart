import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';

/// Icon trạng thái thời tiết theo Figma "Dự báo" (bộ Feather, SVG):
/// mặt trời / mặt trăng vàng nhạt, mây - mưa - dông trắng; trời ít mây là
/// mây + mặt trời (đêm: mặt trăng) nhỏ ở góc trên phải.
class WeatherConditionIcon extends StatelessWidget {
  final ConditionModel condition;
  final bool isDay;
  final double size;

  const WeatherConditionIcon({
    super.key,
    required this.condition,
    this.isDay = true,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    switch (condition.code) {
      case 'CLEAR':
        return _single(isDay ? AppSvgs.sun : AppSvgs.moon, ColorApp.weatherSunIcon);
      case 'MAINLY_CLEAR':
      case 'PARTLY_CLOUDY':
        return _partlyCloudy();
      case 'DRIZZLE':
        return _single(AppSvgs.cloudDrizzle, ColorApp.weatherTextPrimary);
      case 'RAIN':
        return _single(AppSvgs.cloudRain, ColorApp.weatherTextPrimary);
      case 'THUNDERSTORM':
        return _single(AppSvgs.cloudLightning, ColorApp.weatherTextPrimary);
      default:
        // OVERCAST, FOG, SNOW...: Figma không có icon riêng, dùng mây.
        return _single(AppSvgs.cloud, ColorApp.weatherTextPrimary);
    }
  }

  Widget _single(String asset, Color color) =>
      AppSvgIcon(asset, size: size, color: color);

  /// Bố cục theo ô "Bây giờ" của Figma: mây 24 + mặt trời 12 lệch lên phải.
  Widget _partlyCloudy() {
    final double badge = size * 0.5;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: -size * 0.12,
            child: AppSvgIcon(AppSvgs.cloud, size: size, color: ColorApp.weatherTextPrimary),
          ),
          Positioned(
            top: -size * 0.18,
            right: size * 0.08,
            child: AppSvgIcon(
              isDay ? AppSvgs.sunSmall : AppSvgs.moon,
              size: badge,
              color: ColorApp.weatherSunIcon,
            ),
          ),
        ],
      ),
    );
  }
}
