import 'dart:math' as math;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class ChartSeries {
  final String label;
  final Color color;
  final List<double?> values;

  const ChartSeries({
    required this.label,
    required this.color,
    required this.values,
  });
}

class AppLineChart extends StatelessWidget {
  final List<String> labels;
  final List<ChartSeries> series;
  final int? activeIndex;
  final ValueChanged<int>? onSelectIndex;
  final double height;

  const AppLineChart({
    super.key,
    required this.labels,
    required this.series,
    this.activeIndex,
    this.onSelectIndex,
    this.height = 190,
  });

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty || series.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(LocaleKeys.noData, style: OneUiText.mapSheetMeta),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final s in series)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 3,
                    decoration: BoxDecoration(
                      color: s.color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(s.label, style: OneUiText.mapLegendTick),
                ],
              ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: onSelectIndex == null
                  ? null
                  : (details) => _handleTouch(details.localPosition.dx, width),
              onHorizontalDragUpdate: onSelectIndex == null
                  ? null
                  : (details) => _handleTouch(details.localPosition.dx, width),
              child: CustomPaint(
                size: Size(width, height),
                painter: _AppLineChartPainter(
                  labels: labels,
                  series: series,
                  activeIndex: activeIndex,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _handleTouch(double dx, double width) {
    if (labels.length <= 1 || onSelectIndex == null) return;
    const leftPad = 36.0;
    const rightPad = 12.0;
    final chartW = (width - leftPad - rightPad).clamp(1.0, double.infinity);
    final ratio = ((dx - leftPad) / chartW).clamp(0.0, 1.0);
    final idx = (ratio * (labels.length - 1)).round();
    onSelectIndex!(idx.clamp(0, labels.length - 1));
  }
}

class _AppLineChartPainter extends CustomPainter {
  final List<String> labels;
  final List<ChartSeries> series;
  final int? activeIndex;

  _AppLineChartPainter({
    required this.labels,
    required this.series,
    this.activeIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 36.0;
    const rightPad = 12.0;
    const topPad = 10.0;
    const bottomPad = 24.0;

    final chartW = math.max(10.0, size.width - leftPad - rightPad);
    final chartH = math.max(10.0, size.height - topPad - bottomPad);

    double minV = double.infinity;
    double maxV = double.negativeInfinity;
    for (final s in series) {
      for (final v in s.values) {
        if (v != null && v.isFinite) {
          if (v < minV) minV = v;
          if (v > maxV) maxV = v;
        }
      }
    }
    if (!minV.isFinite || !maxV.isFinite) {
      minV = 0;
      maxV = 1;
    }
    if ((maxV - minV).abs() < 1e-6) {
      minV -= 1;
      maxV += 1;
    } else {
      final pad = (maxV - minV) * 0.1;
      minV -= pad;
      maxV += pad;
    }

    final gridPaint = Paint()
      ..color = ColorApp.accountDivider
      ..strokeWidth = 1;

    // 3 horizontal grid lines + Y labels
    for (int i = 0; i <= 2; i++) {
      final t = i / 2.0;
      final y = topPad + chartH * (1 - t);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
      final val = minV + (maxV - minV) * t;
      final tp = TextPainter(
        text: TextSpan(
          text: val.toStringAsFixed(val.abs() >= 100 ? 0 : 1),
          style: OneUiText.mapLegendTick,
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: leftPad - 4);
      tp.paint(canvas, Offset(leftPad - tp.width - 4, y - tp.height / 2));
    }

    double xOf(int i) => labels.length <= 1
        ? leftPad + chartW / 2
        : leftPad + chartW * (i / (labels.length - 1));

    double yOf(double v) =>
        topPad + chartH * (1 - ((v - minV) / (maxV - minV)).clamp(0.0, 1.0));

    // Active cursor vertical line
    if (activeIndex != null &&
        activeIndex! >= 0 &&
        activeIndex! < labels.length) {
      final cx = xOf(activeIndex!);
      final cursorPaint = Paint()
        ..color = ColorApp.accountAccent.withValues(alpha: 0.45)
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(cx, topPad),
        Offset(cx, topPad + chartH),
        cursorPaint,
      );
    }

    // Series lines + points
    for (final s in series) {
      final linePaint = Paint()
        ..color = s.color
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final path = Path();
      bool started = false;
      for (int i = 0; i < labels.length && i < s.values.length; i++) {
        final v = s.values[i];
        if (v == null || !v.isFinite) {
          started = false;
          continue;
        }
        final pt = Offset(xOf(i), yOf(v));
        if (!started) {
          path.moveTo(pt.dx, pt.dy);
          started = true;
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(path, linePaint);

      if (activeIndex != null &&
          activeIndex! >= 0 &&
          activeIndex! < s.values.length) {
        final v = s.values[activeIndex!];
        if (v != null && v.isFinite) {
          final pt = Offset(xOf(activeIndex!), yOf(v));
          canvas.drawCircle(pt, 4.5, Paint()..color = ColorApp.white);
          canvas.drawCircle(pt, 3.2, Paint()..color = s.color);
        }
      }
    }

    // X-axis labels (first, middle, last)
    final indices = <int>{
      0,
      if (labels.length > 2) labels.length ~/ 2,
      if (labels.length > 1) labels.length - 1,
    };
    for (final i in indices) {
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: OneUiText.mapLegendTick),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (xOf(i) - tp.width / 2)
          .clamp(leftPad, leftPad + chartW - tp.width);
      tp.paint(canvas, Offset(x, topPad + chartH + 6));
    }
  }

  @override
  bool shouldRepaint(covariant _AppLineChartPainter oldDelegate) =>
      oldDelegate.labels != labels ||
      oldDelegate.series != series ||
      oldDelegate.activeIndex != activeIndex;
}
