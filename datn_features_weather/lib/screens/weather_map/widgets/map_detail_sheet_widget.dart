import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_selection_model.dart';
import '../model/map_weather_model.dart';
import 'item_map_metric.dart';

class MapDetailSheetWidget extends StatelessWidget {
  final MapSelectionModel selection;
  final VoidCallback onClose;

  final DateTime? forecastAt;

  final Widget? timeline;

  const MapDetailSheetWidget({
    super.key,
    required this.selection,
    required this.onClose,
    this.forecastAt,
    this.timeline,
  });

  static const double _bottomGap = 17;

  @override
  Widget build(BuildContext context) {
    final double inset = MediaQuery.paddingOf(context).bottom;
    final double bottomGap = inset > _bottomGap ? inset : _bottomGap;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: ColorApp.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(color: ColorApp.mapShadow, blurRadius: 34, offset: Offset(0, 16)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ColorApp.mapDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _buildHeader(),
              if (timeline != null) ...[const SizedBox(height: 10), timeline!],
              const SizedBox(height: 8),
              Text(
                formatDataLine(selection.observedAt, selection.source, forecastAt: forecastAt),
                style: OneUiText.mapSheetMeta,
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: ColorApp.mapDivider),
              ..._buildBody(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final String? subtitle = selection.kind == MapSelectionKind.province
        ? null
        : selection.subtitle;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selection.title,
                style: OneUiText.mapSheetTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null && subtitle != selection.title) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: OneUiText.mapSheetMeta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        InkWell(
          onTap: onClose,
          customBorder: const CircleBorder(),
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.close, size: 18, color: ColorApp.mapTextMuted),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildBody() {
    if (selection.loading) {
      return [_buildMessage(LocaleKeys.mapLocating, loading: true)];
    }
    if (selection.outsideVietnam) {
      return [_buildMessage(LocaleKeys.mapOutsideVietnam)];
    }
    final WeatherMetricsModel? m = selection.metrics;
    if (m == null || !selection.hasWeather) {
      return [_buildMessage(LocaleKeys.mapNoPlaceData)];
    }
    return [
      _buildCurrent(m),
      const Divider(height: 1, thickness: 1, color: ColorApp.mapDivider),
      const SizedBox(height: 13),
      _buildGrid(m),
    ];
  }

  Widget _buildCurrent(WeatherMetricsModel m) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(formatTempDegree(m.temp), style: OneUiText.mapSheetTemperature),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  describeWeatherCode(m.weatherCode, isDay: m.isDay),
                  style: OneUiText.mapSheetCondition,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (m.feelsLike != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${LocaleKeys.mapFeelsLike} ${formatTempDegree(m.feelsLike)}',
                    style: OneUiText.mapSheetFeelsLike,
                  ),
                ],
              ],
            ),
          ),
          Icon(
            weatherCodeIcon(m.weatherCode, isDay: m.isDay),
            size: 36,
            color: ColorApp.mapAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(WeatherMetricsModel m) {
    final List<ItemMapMetric> items = [
      ItemMapMetric(
        icon: Icons.thermostat,
        iconColor: ColorApp.mapIconBlue,
        label: LocaleKeys.mapMetricTemp,
        value: formatTempUnit(m.temp),
      ),
      ItemMapMetric(
        icon: Icons.water_drop_outlined,
        iconColor: ColorApp.mapAccent,
        label: LocaleKeys.mapMetricHumidity,
        value: formatPercent(m.humidity),
      ),
      ItemMapMetric(
        icon: Icons.air,
        iconColor: ColorApp.mapTextMuted,
        label: windLabel(m.windDirection),
        value: formatWindKmh(m.windSpeed),
      ),
      ItemMapMetric(
        icon: Icons.wb_sunny_outlined,
        iconColor: ColorApp.mapIconAmber,
        label: LocaleKeys.mapMetricUv,
        value: formatUvLevel(m.uvIndex),
      ),
      ItemMapMetric(
        icon: Icons.speed,
        iconColor: ColorApp.mapTextMuted,
        label: LocaleKeys.mapMetricPressure,
        value: formatPressureHpa(m.pressure),
      ),
      ItemMapMetric(
        icon: Icons.grain,
        iconColor: ColorApp.mapIconBlue,
        label: LocaleKeys.mapMetricRain,
        value: formatPrecipMm(m.precipitation),
      ),
    ];
    return Column(
      children: [
        for (int row = 0; row < items.length; row += 2) ...[
          if (row > 0) const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: items[row]),
              const SizedBox(width: 9),
              Expanded(child: items[row + 1]),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildMessage(String text, {bool loading = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          if (loading)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: ColorApp.mapAccent),
            )
          else
            const Icon(Icons.cloud_outlined, size: 18, color: ColorApp.mapTextMuted),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: OneUiText.mapSheetCondition)),
        ],
      ),
    );
  }
}

IconData weatherCodeIcon(int? code, {bool? isDay}) {
  final bool day = isDay ?? true;
  if (code == null) return Icons.cloud_outlined;
  if (code == 0) return day ? Icons.wb_sunny_outlined : Icons.nightlight_outlined;
  if (code == 1 || code == 2) return day ? Icons.wb_cloudy_outlined : Icons.cloud_outlined;
  if (code >= 95 || code == 82) return Icons.thunderstorm_outlined;
  if ((code >= 51 && code <= 67) || code == 80 || code == 81) return Icons.grain;
  return Icons.cloud_outlined;
}
