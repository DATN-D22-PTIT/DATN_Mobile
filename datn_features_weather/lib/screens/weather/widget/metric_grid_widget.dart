import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import '../util/weather_util.dart';

/// Lưới 4 chỉ số: UV, Gió, Độ ẩm, Áp suất.
class MetricGridWidget extends StatelessWidget {
  final HourlyItemModel? current;

  const MetricGridWidget({super.key, this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _MetricTile(
          icon: AppSvgs.sun,
          label: LocaleKeys.metricUv,
          value: formatUv(current?.uvIndex),
        ),
        const SizedBox(width: 8),
        _MetricTile(
          icon: AppSvgs.wind,
          label: LocaleKeys.metricWind,
          value: formatWind(current?.windSpeed),
        ),
        const SizedBox(width: 8),
        _MetricTile(
          icon: AppSvgs.droplet,
          label: LocaleKeys.metricHumidity,
          value: formatHumidity(current?.humidity),
        ),
        const SizedBox(width: 8),
        _MetricTile(
          icon: AppSvgs.activity,
          label: LocaleKeys.metricPressure,
          value: formatPressure(current?.pressure),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  /// Đường dẫn SVG trong [AppSvgs].
  final String icon;
  final String label;
  final String value;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: ColorApp.weatherCardOverlay,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorApp.weatherCardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                AppSvgIcon(icon, size: 15, color: ColorApp.weatherTextSoft),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    label,
                    style: OneUiText.weatherMetricLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(value, style: OneUiText.weatherMetricValue),
          ],
        ),
      ),
    );
  }
}
