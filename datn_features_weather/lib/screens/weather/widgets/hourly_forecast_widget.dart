import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import 'weather_condition_icon.dart';
import 'weather_glass_card.dart';

class HourlyForecastWidget extends StatelessWidget {
  final List<HourlyItemModel> items;
  final VoidCallback? onTap;

  const HourlyForecastWidget({super.key, required this.items, this.onTap});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    if (items.isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: WeatherGlassCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(LocaleKeys.hourlyTitle,
                    style: OneUiText.weatherSectionTitle),
                const SizedBox(width: 6),
                const AppSvgIcon(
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
