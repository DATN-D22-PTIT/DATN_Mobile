import 'dart:math' as math;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import '../util/weather_util.dart';
import 'weather_condition_icon.dart';

class DailyForecastWidget extends StatelessWidget {
  final List<DailyItemModel> items;
  final VoidCallback? onTap;

  const DailyForecastWidget({super.key, required this.items, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final lows = items.map((e) => e.tempMin).whereType<double>().toList();
    final highs = items.map((e) => e.tempMax).whereType<double>().toList();
    final double globalMin = lows.isEmpty ? 0 : lows.reduce(math.min);
    final double globalMax = highs.isEmpty ? 1 : highs.reduce(math.max);
    final double range =
        (globalMax - globalMin) == 0 ? 1 : (globalMax - globalMin);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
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
                Text(LocaleKeys.dailyTitle,
                    style: OneUiText.weatherSectionTitle),
                SizedBox(width: 6),
                AppSvgIcon(
                  AppSvgs.calendar,
                  size: 12,
                  color: ColorApp.weatherTextFrost,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < items.length; i++) ...[
              _buildDayRow(items[i], i, globalMin, range),
              if (i != items.length - 1)
                const Divider(
                  height: 18,
                  thickness: 1,
                  color: ColorApp.weatherDivider,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayRow(
    DailyItemModel item,
    int index,
    double globalMin,
    double range,
  ) {
    final double? low = item.tempMin;
    final double? high = item.tempMax;

    double startFraction = 0;
    double widthFraction = 0.2;
    if (low != null && high != null) {
      startFraction = ((low - globalMin) / range).clamp(0.0, 1.0);
      widthFraction = ((high - low) / range).clamp(0.08, 1.0 - startFraction);
    }

    return SizedBox(
      height: 24,
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: Text(
              formatDayLabel(item, index),
              style: OneUiText.weatherDayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          WeatherConditionIcon(condition: item.condition, size: 22),
          const SizedBox(width: 12),
          SizedBox(
            width: 30,
            child: Text(
              formatTemp(low),
              textAlign: TextAlign.right,
              style: OneUiText.weatherDayTemperatureLow,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: SizedBox(
                    height: 5,
                    width: constraints.maxWidth,
                    child: Stack(
                      children: [
                        Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: ColorApp.weatherRangeTrack,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        Positioned(
                          left: startFraction * constraints.maxWidth,
                          child: Container(
                            width: widthFraction * constraints.maxWidth,
                            height: 5,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  ColorApp.weatherRangeStart,
                                  ColorApp.weatherRangeEnd,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 30,
            child: Text(
              formatTemp(high),
              textAlign: TextAlign.right,
              style: OneUiText.weatherDayTemperatureHigh,
            ),
          ),
        ],
      ),
    );
  }
}
