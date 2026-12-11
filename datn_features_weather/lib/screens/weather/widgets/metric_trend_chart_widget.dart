import 'dart:math' as math;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import '../model/weather_model.dart';
import 'weather_glass_card.dart';

enum _TrendMetric { humidity, wind, rain, temp }

enum _TrendRange { hourly, daily }

class MetricTrendChartWidget extends StatefulWidget {
  final WeatherModel weather;

  const MetricTrendChartWidget({super.key, required this.weather});

  @override
  State<MetricTrendChartWidget> createState() => _MetricTrendChartWidgetState();
}

class _MetricTrendChartWidgetState extends State<MetricTrendChartWidget> {
  _TrendMetric _metric = _TrendMetric.humidity;
  _TrendRange _range = _TrendRange.hourly;

  static const int _hourlyPoints = 24;
  static const int _dailyPoints = 7;

  String _metricLabel(_TrendMetric m) => switch (m) {
        _TrendMetric.humidity => LocaleKeys.trendHumidity,
        _TrendMetric.wind => LocaleKeys.trendWind,
        _TrendMetric.rain => LocaleKeys.trendRain,
        _TrendMetric.temp => LocaleKeys.trendTemp,
      };

  String get _unit {
    final PersonalPreferences prefs = PersonalPreferences.instance;
    return switch (_metric) {
      _TrendMetric.humidity || _TrendMetric.rain => '%',
      _TrendMetric.wind => prefs.windLabel,
      _TrendMetric.temp => prefs.temperatureUnit,
    };
  }

  List<_Point> _points() {
    final PersonalPreferences prefs = PersonalPreferences.instance;
    double? convert(double? v) {
      if (v == null) return null;
      return switch (_metric) {
        _TrendMetric.wind => prefs.windFromMs(v),
        _TrendMetric.temp => prefs.temperature(v),
        _ => v,
      };
    }

    if (_range == _TrendRange.hourly) {
      return [
        for (final HourlyItemModel h
            in widget.weather.hourly.take(_hourlyPoints))
          _Point(
            formatHourLabel(h),
            convert(switch (_metric) {
              _TrendMetric.humidity => h.humidity,
              _TrendMetric.wind => h.windSpeed,
              _TrendMetric.rain => h.precipitationProbability,
              _TrendMetric.temp => h.temperature,
            }),
          ),
      ];
    }
    final List<DailyItemModel> days =
        widget.weather.daily.take(_dailyPoints).toList();
    return [
      for (int i = 0; i < days.length; i++)
        _Point(
          formatDayLabel(days[i], i),
          convert(switch (_metric) {
            _TrendMetric.humidity => days[i].humidityAvg,
            _TrendMetric.wind => days[i].windSpeedAvg,
            _TrendMetric.rain => days[i].precipitationProbability,
            _TrendMetric.temp => days[i].tempMax,
          }),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final List<_Point> points = _points();
    final List<double> values =
        points.map((p) => p.value).whereType<double>().toList();
    return WeatherGlassCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(LocaleKeys.trendChartTitle,
                    style: OneUiText.weatherSectionTitle),
              ),
              _Segment<_TrendRange>(
                values: _TrendRange.values,
                selected: _range,
                label: (r) => r == _TrendRange.hourly
                    ? LocaleKeys.trendRangeHourly
                    : LocaleKeys.trendRangeDaily,
                onChanged: (r) => setState(() => _range = r),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _Segment<_TrendMetric>(
              values: _TrendMetric.values,
              selected: _metric,
              label: _metricLabel,
              onChanged: (m) => setState(() => _metric = m),
            ),
          ),
          const SizedBox(height: 16),
          if (values.length < 2)
            const SizedBox(height: 100)
          else
            SizedBox(
              height: 140,
              child: CustomPaint(
                size: Size.infinite,
                painter: _TrendPainter(
                  points: points,
                  // Nhiều điểm thì chỉ ghi nhãn / số cách vài điểm cho khỏi chồng.
                  labelEvery: points.length > 12 ? 4 : 1,
                  valueLabels: points.length <= 8,
                  lineColor: ColorApp.weatherTextPrimary,
                  areaTop: ColorApp.weatherChartAreaTop,
                  areaBottom: ColorApp.weatherChartAreaBottom,
                  labelStyle: OneUiText.weatherChartAxisLabel,
                  valueStyle: OneUiText.weatherChartTitle,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Stat(
                    label: LocaleKeys.trendStatMax,
                    unit: _unit,
                    value: values.isEmpty ? null : values.reduce(math.max)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stat(
                    label: LocaleKeys.trendStatMin,
                    unit: _unit,
                    value: values.isEmpty ? null : values.reduce(math.min)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stat(
                    label: LocaleKeys.trendStatAvg,
                    unit: _unit,
                    value: values.isEmpty
                        ? null
                        : values.reduce((a, b) => a + b) / values.length),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Point {
  final String label;
  final double? value;

  const _Point(this.label, this.value);
}

/// Nhóm nút chọn dạng viên thuốc.
class _Segment<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  const _Segment({
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final T v in values) ...[
          GestureDetector(
            onTap: () => onChanged(v),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: v == selected
                    ? ColorApp.weatherTextPrimary
                    : ColorApp.weatherCardOverlay,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: ColorApp.weatherCardBorder),
              ),
              child: Text(
                label(v),
                style: OneUiText.weatherMetricLabel.copyWith(
                  color: v == selected
                      ? ColorApp.accountAccent
                      : ColorApp.weatherTextPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (v != values.last) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final double? value;
  final String unit;

  const _Stat({required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: ColorApp.weatherCardOverlay,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorApp.weatherCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: OneUiText.weatherMetricLabel),
          const SizedBox(height: 2),
          Text(
            value == null ? '--' : '${value!.toStringAsFixed(1)}$unit',
            style: OneUiText.weatherMetricValue,
          ),
        ],
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<_Point> points;
  final int labelEvery;
  final bool valueLabels;
  final Color lineColor;
  final Color areaTop;
  final Color areaBottom;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  const _TrendPainter({
    required this.points,
    required this.labelEvery,
    required this.valueLabels,
    required this.lineColor,
    required this.areaTop,
    required this.areaBottom,
    required this.labelStyle,
    required this.valueStyle,
  });

  static const double _dot = 3;
  static const double _labelHeight = 16;
  static const double _topPad = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final List<double> values =
        points.map((p) => p.value).whereType<double>().toList();
    final double chartBottom = size.height - _labelHeight;
    if (values.length < 2 || chartBottom <= _topPad) return;

    double lo = values.reduce(math.min);
    double hi = values.reduce(math.max);
    if (hi - lo < 1) {
      hi += 1;
      lo -= 1;
    }
    final int n = points.length;
    final double usable = chartBottom - _topPad - _dot;

    final List<Offset?> pos = [
      for (int i = 0; i < n; i++)
        points[i].value == null
            ? null
            : Offset(
                n == 1 ? size.width / 2 : size.width * i / (n - 1),
                _topPad + (1 - (points[i].value! - lo) / (hi - lo)) * usable,
              ),
    ];
    final List<Offset> line = pos.whereType<Offset>().toList();

    final Path stroke = Path()..moveTo(line.first.dx, line.first.dy);
    for (final Offset o in line.skip(1)) {
      stroke.lineTo(o.dx, o.dy);
    }
    final Path area = Path.from(stroke)
      ..lineTo(line.last.dx, chartBottom)
      ..lineTo(line.first.dx, chartBottom)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [areaTop, areaBottom],
        ).createShader(Rect.fromLTWH(0, 0, size.width, chartBottom)),
    );
    canvas.drawPath(
      stroke,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = lineColor
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final Paint dotPaint = Paint()..color = lineColor;
    for (int i = 0; i < n; i++) {
      final Offset? o = pos[i];
      if (o == null) continue;
      canvas.drawCircle(o, _dot, dotPaint);
      if (valueLabels) {
        // Số nằm hẳn phía trên chấm, không bị đường kẻ đè lên.
        _text(canvas, size, points[i].value!.round().toString(), valueStyle,
            Offset(o.dx, o.dy - _dot - 2),
            above: true);
      }
      if (i % labelEvery == 0) {
        _text(canvas, size, points[i].label, labelStyle,
            Offset(o.dx, chartBottom + 4));
      }
    }
  }

  void _text(
      Canvas canvas, Size size, String text, TextStyle style, Offset center,
      {bool above = false}) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final double dx =
        (center.dx - painter.width / 2).clamp(0.0, size.width - painter.width);
    painter.paint(
        canvas, Offset(dx, above ? center.dy - painter.height : center.dy));
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.points != points || old.labelEvery != labelEvery;
}
