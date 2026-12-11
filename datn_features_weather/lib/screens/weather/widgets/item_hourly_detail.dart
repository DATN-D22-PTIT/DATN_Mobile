import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import 'weather_condition_icon.dart';

class ItemHourlyDetail extends StatelessWidget {
  final HourlyItemModel item;
  final bool isFirst;
  final bool isLast;

  const ItemHourlyDetail({
    super.key,
    required this.item,
    required this.isFirst,
    required this.isLast,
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
            top: isFirst ? _side : BorderSide.none,
            bottom: isLast ? _side : BorderSide.none,
          ),
          borderRadius: BorderRadius.vertical(
            top: isFirst ? const Radius.circular(22) : Radius.zero,
            bottom: isLast ? const Radius.circular(22) : Radius.zero,
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: 50, child: _buildRow()),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: 66,
            child: Text(
              formatHourLabel(item),
              style: OneUiText.weatherHourRowTime,
            ),
          ),
          WeatherConditionIcon(
            condition: item.condition,
            isDay: item.isDay,
            size: 24,
          ),
          const SizedBox(width: 34),
          SizedBox(
            width: 44,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatTemp(item.temperature),
                maxLines: 1,
                style: OneUiText.weatherHourTemperature,
              ),
            ),
          ),
          const SizedBox(width: 24),
          const AppSvgIcon(
            AppSvgs.droplet,
            size: 13,
            color: ColorApp.weatherTextLow,
          ),
          const SizedBox(width: 4),
          Text(
            formatPrecip(item.precipitationProbability),
            style: OneUiText.weatherPrecipText,
          ),
        ],
      ),
    );
  }
}
