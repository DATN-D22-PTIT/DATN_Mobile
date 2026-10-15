import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import '../util/weather_util.dart';
import 'weather_condition_icon.dart';

class HourlyForecastWidget extends StatelessWidget {
  final List<HourlyItemModel> items;
  final VoidCallback? onTap;

  const HourlyForecastWidget({super.key, required this.items, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: BoxDecoration(
          color: ColorApp.weatherCardOverlay,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: ColorApp.weatherCardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Text(LocaleKeys.hourlyTitle,
                    style: OneUiText.weatherSectionTitle),
                SizedBox(width: 6),
                AppSvgIcon(
                  AppSvgs.clock,
                  size: 12,
                  color: ColorApp.weatherTextFrost,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    SizedBox(width: 56, child: _buildHourColumn(items[i])),
                    if (i != items.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHourColumn(HourlyItemModel item) {
    return Column(
      children: [
        Text(formatHourLabel(item), style: OneUiText.weatherHourLabel),
        const SizedBox(height: 10),
        WeatherConditionIcon(
          condition: item.condition,
          isDay: item.isDay,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          formatTemp(item.temperature),
          style: OneUiText.weatherHourTemperature,
        ),
      ],
    );
  }
}
