import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import '../util/weather_util.dart';

class HighlightIndicesWidget extends StatelessWidget {
  final HourlyItemModel? current;

  const HighlightIndicesWidget({super.key, this.current});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
              Text(LocaleKeys.highlightTitle,
                  style: OneUiText.weatherSectionTitle),
              SizedBox(width: 6),
              Icon(
                Icons.star_border,
                size: 12,
                color: ColorApp.weatherTextFrost,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _HighlightItem(
                icon: Icons.wb_sunny,
                label: LocaleKeys.metricUv,
                value: formatUvWithLevel(current?.uvIndex),
              ),
              _HighlightItem(
                icon: Icons.air,
                label: LocaleKeys.metricWind,
                value: formatWindKmh(current?.windSpeed),
              ),
              _HighlightItem(
                icon: Icons.water_drop,
                label: LocaleKeys.metricHumidity,
                value: formatHumidity(current?.humidity),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HighlightItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HighlightItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: ColorApp.weatherTextLow),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: OneUiText.weatherHighlightLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: OneUiText.weatherHighlightValue),
        ],
      ),
    );
  }
}
