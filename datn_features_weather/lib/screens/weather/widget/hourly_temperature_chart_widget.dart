import 'dart:math' as math;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import '../util/weather_util.dart';

class HourlyTemperatureChartWidget extends StatelessWidget {
  final List<HourlyItemModel> items;

  const HourlyTemperatureChartWidget({super.key, required this.items});

  static const int _maxPoints = 8;

  @override
  Widget build(BuildContext context) {
    final data = items
        .where((e) => e.temperature != null)
        .take(_maxPoints)
        .toList();
    if (data.length < 2) return const SizedBox.shrink();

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
              Text(LocaleKeys.hourlyChartTitle,
                  style: OneUiText.weatherChartTitle),
              Spacer(),
              Icon(
                Icons.thermostat,
                size: 15,
                color: ColorApp.weatherTextPrimary,
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 128,
            child: CustomPaint(
              size: Size.infinite,
              painter: _TemperatureChartPainter(
                temperatures: data.map((e) => e.temperature!).toList(),
                labels: data.map(formatHourLabel).toList(),
                lineColor: ColorApp.weatherTextPrimary,
                dotColor: ColorApp.weatherTextPrimary,
                areaTop: ColorApp.weatherChartAreaTop,
                areaBottom: ColorApp.weatherChartAreaBottom,
                labelStyle: OneUiText.weatherChartAxisLabel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemperatureChartPainter extends CustomPainter {
  final List<double> temperatures;
  final List<String> labels;
  final Color lineColor;
  final Color dotColor;
  final Color areaTop;
  final Color areaBottom;
  final TextStyle labelStyle;

  const _TemperatureChartPainter({
    required this.temperatures,
    required this.labels,
    required this.lineColor,
    required this.dotColor,
    required this.areaTop,
    required this.areaBottom,
    required this.labelStyle,
  });

  static const double _dotRadius = 3;
  static const double _labelHeight = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final int count = temperatures.length;
    final double chartHeight = size.height - _labelHeight;
    if (count < 2 || chartHeight <= 0) return;

    double minTemp = temperatures.reduce(math.min);
    double maxTemp = temperatures.reduce(math.max);
    if (maxTemp - minTemp < 1) {
      maxTemp += 1;
      minTemp -= 1;
    }
    final double range = maxTemp - minTemp;
    final double usableHeight = chartHeight - _dotRadius * 2;

    final List<Offset> points = [];
    for (int i = 0; i < count; i++) {
      final double norm = (temperatures[i] - minTemp) / range;
      final double dx = size.width * i / (count - 1);
      final double dy = _dotRadius + (1 - norm) * usableHeight;
      points.add(Offset(dx.clamp(_dotRadius, size.width - _dotRadius), dy));
    }

    _paintArea(canvas, size, points, chartHeight);
    _paintLine(canvas, points);
    _paintDots(canvas, points);
    _paintLabels(canvas, size, points, chartHeight);
  }

  void _paintArea(
    Canvas canvas,
    Size size,
    List<Offset> points,
    double chartHeight,
  ) {
    final Path area = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      area.lineTo(points[i].dx, points[i].dy);
    }
    area.lineTo(points.last.dx, chartHeight);
    area.lineTo(points.first.dx, chartHeight);
    area.close();

    final Paint paint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [areaTop, areaBottom],
      ).createShader(Rect.fromLTWH(0, 0, size.width, chartHeight));
    canvas.drawPath(area, paint);
  }

  void _paintLine(Canvas canvas, List<Offset> points) {
    final Path line = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      line.lineTo(points[i].dx, points[i].dy);
    }
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = lineColor
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(line, paint);
  }

  void _paintDots(Canvas canvas, List<Offset> points) {
    final Paint paint = Paint()
      ..style = PaintingStyle.fill
      ..color = dotColor;
    for (final point in points) {
      canvas.drawCircle(point, _dotRadius, paint);
    }
  }

  void _paintLabels(
    Canvas canvas,
    Size size,
    List<Offset> points,
    double chartHeight,
  ) {
    for (int i = 0; i < points.length; i++) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: labels[i], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final double dx = (points[i].dx - painter.width / 2)
          .clamp(0.0, size.width - painter.width);
      painter.paint(canvas, Offset(dx, chartHeight + 4));
    }
  }

  @override
  bool shouldRepaint(covariant _TemperatureChartPainter oldDelegate) {
    return oldDelegate.temperatures != temperatures ||
        oldDelegate.labels != labels;
  }
}
