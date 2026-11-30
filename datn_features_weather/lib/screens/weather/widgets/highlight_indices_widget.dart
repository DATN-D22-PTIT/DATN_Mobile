import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';

class HighlightIndicesWidget extends StatelessWidget {
  final HourlyItemModel? current;

  const HighlightIndicesWidget({super.key, this.current});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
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
          Row(
            children: [
              Text(LocaleKeys.highlightTitle,
                  style: OneUiText.weatherSectionTitle),
              const SizedBox(width: 6),
              const Icon(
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
                icon: AppSvgs.sun,
                label: LocaleKeys.metricUv,
                value: formatUvWithLevel(current?.uvIndex),
              ),
              _HighlightItem(
                icon: AppSvgs.wind,
                label: LocaleKeys.metricWind,
                value: formatWindKmh(current?.windSpeed),
              ),
              _HighlightItem(
                icon: AppSvgs.droplet,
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
  final String icon;
  final String label;
  final String value;

  const _HighlightItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppSvgIcon(icon, size: 16, color: ColorApp.weatherTextSoft),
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
