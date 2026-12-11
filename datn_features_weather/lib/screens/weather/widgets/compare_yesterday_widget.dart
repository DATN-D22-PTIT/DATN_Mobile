import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/compare_model.dart';
import 'weather_glass_card.dart';

class CompareYesterdayWidget extends StatelessWidget {
  final CompareModel compare;

  const CompareYesterdayWidget({super.key, required this.compare});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return WeatherGlassCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.compareTitle, style: OneUiText.weatherSectionTitle),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(flex: 5, child: SizedBox.shrink()),
              Expanded(
                flex: 3,
                child: Text(LocaleKeys.compareYesterday,
                    textAlign: TextAlign.center,
                    style: OneUiText.weatherColumnLabel),
              ),
              Expanded(
                flex: 3,
                child: Text(LocaleKeys.compareToday,
                    textAlign: TextAlign.center,
                    style: OneUiText.weatherColumnLabel),
              ),
              const Expanded(flex: 3, child: SizedBox.shrink()),
            ],
          ),
          for (int i = 0; i < compare.metrics.length; i++) ...[
            if (i > 0)
              const Divider(
                  height: 14, thickness: 1, color: ColorApp.weatherDivider),
            _CompareRow(metric: compare.metrics[i]),
          ],
        ],
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  final CompareMetricModel metric;

  const _CompareRow({required this.metric});

  @override
  Widget build(BuildContext context) {
    final _Format f = _Format.of(metric.metric);
    final double? delta = f.delta(metric);
    final bool flat = delta == null || delta == 0;
    final bool up = !flat && delta > 0;
    final Color color = flat
        ? ColorApp.weatherTextFrost
        : (up ? ColorApp.weatherTrendUp : ColorApp.weatherTrendDown);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(f.label,
                style: OneUiText.weatherMetricLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            flex: 3,
            child: Text(f.value(metric.yesterday),
                textAlign: TextAlign.center,
                style: OneUiText.weatherDayTemperatureLow),
          ),
          Expanded(
            flex: 3,
            child: Text(f.value(metric.today),
                textAlign: TextAlign.center,
                style: OneUiText.weatherDayTemperatureHigh),
          ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!flat)
                  Icon(up ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 12, color: color),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    flat ? LocaleKeys.compareFlat : f.text(delta.abs()),
                    style: OneUiText.weatherMetricLabel.copyWith(color: color),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Đổi đơn vị + làm tròn theo [decimals]; độ chênh tính từ hai số đã làm tròn để
/// khớp với hai cột đang hiển thị (27°C / 27°C thì "Không đổi", không phải "↓ 1°C").
class _Format {
  final String label;
  final double Function(double) _convert;
  final int decimals;
  final String suffix;

  const _Format(this.label, this._convert, this.decimals, this.suffix);

  double _shown(double v) =>
      double.parse(_convert(v).toStringAsFixed(decimals));

  String text(double shown) => '${shown.toStringAsFixed(decimals)}$suffix';

  String value(double? v) => v == null ? '--' : text(_shown(v));

  double? delta(CompareMetricModel m) {
    if (m.today != null && m.yesterday != null) {
      return double.parse(
          (_shown(m.today!) - _shown(m.yesterday!)).toStringAsFixed(decimals));
    }
    return m.delta == null ? null : _shown(m.delta!) - _shown(0);
  }

  static _Format of(String code) {
    final PersonalPreferences prefs = PersonalPreferences.instance;
    switch (code) {
      case 'TEMP_AVG':
        return _Format(LocaleKeys.compareTempAvg, prefs.temperature, 0,
            prefs.temperatureUnit);
      case 'HUMIDITY_AVG':
        return _Format(LocaleKeys.compareHumidityAvg, (v) => v, 0, '%');
      case 'PRECIP_TOTAL':
        return _Format(LocaleKeys.comparePrecipTotal, (v) => v, 1, ' mm');
      default:
        return _Format(LocaleKeys.compareWindAvg, prefs.windFromMs, 1,
            ' ${prefs.windLabel}');
    }
  }
}
