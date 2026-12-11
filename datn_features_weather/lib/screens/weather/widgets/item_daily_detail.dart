import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import 'weather_condition_icon.dart';

class ItemDailyDetail extends StatelessWidget {
  final DailyItemModel item;
  final int index;
  final bool isLast;
  final double globalMin;
  final double globalMax;

  const ItemDailyDetail({
    super.key,
    required this.item,
    required this.index,
    required this.isLast,
    required this.globalMin,
    required this.globalMax,
  });

  static const BorderSide _side = BorderSide(color: ColorApp.weatherCardBorder);

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ColorApp.weatherCardOverlay,
          border: Border(
            left: _side,
            right: _side,
            bottom: isLast ? _side : BorderSide.none,
          ),
          borderRadius: BorderRadius.vertical(
            bottom: isLast ? const Radius.circular(22) : Radius.zero,
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: 54, child: _buildRow()),
            if (!isLast)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: ColorApp.weatherDivider,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow() {
    final double min = globalMin - 1;
    final double max = globalMax + 1;
    final double range = (max - min) == 0 ? 1 : (max - min);
    final double start =
        (((item.tempMin ?? min) - min) / range).clamp(0.0, 1.0);
    final double end = (((item.tempMax ?? min) - min) / range).clamp(0.0, 1.0);
    final double widthFraction = (end - start).clamp(0.04, 1.0 - start);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formatDayLabel(item, index),
                  style: OneUiText.weatherDayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.condition.description,
                  style: OneUiText.weatherDailyDesc,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          WeatherConditionIcon(condition: item.condition, size: 24),
          const SizedBox(width: 10),
          SizedBox(
            width: 40,
            // "25°C" / "-10°F": thu nhỏ thay vì để đơn vị rớt dòng.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatTemp(item.tempMin),
                maxLines: 1,
                style: OneUiText.weatherDayTemperatureLow,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SizedBox(
                  height: 5,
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
                        left: start * constraints.maxWidth,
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
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 40,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                formatTemp(item.tempMax),
                maxLines: 1,
                style: OneUiText.weatherDayTemperatureHigh,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
