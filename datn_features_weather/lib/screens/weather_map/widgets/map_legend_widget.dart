import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_config_model.dart';

class MapLegendWidget extends StatelessWidget {
  final MapLayerModel layer;

  const MapLegendWidget({super.key, required this.layer});

  static const double _barHeight = 150;
  static const double _barWidth = 14;
  static const double _tickHeight = 10;

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final List<MapColorStop> stops = layer.stops;
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 6, 12),
        decoration: BoxDecoration(
          color: ColorApp.mapButton,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
                color: ColorApp.mapShadow,
                blurRadius: 12,
                offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(layer.legendTitle, style: OneUiText.mapLegendTitle),
            const SizedBox(height: 7),
            SizedBox(
              height: _barHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: _barWidth,
                    height: _barHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_barWidth / 2),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          for (final MapColorStop s in stops) _parseHex(s.hex)
                        ],
                        stops: [
                          for (final MapColorStop s in stops)
                            layerFraction(layer, s.value)
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 28,
                    height: _barHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final double tick in layer.ticks) _buildTick(tick),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTick(double tick) {
    final double fraction = layerFraction(layer, tick);
    final bool isMax = tick >= layer.maxValue;
    final double top = (1 - fraction) * _barHeight - _tickHeight / 2;
    return Positioned(
      top: top,
      left: 0,
      child: Text(
        isMax
            ? '${formatTick(layer.displayValue(tick))}+'
            : formatTick(layer.displayValue(tick)),
        style: OneUiText.mapLegendTick,
      ),
    );
  }

  static Color _parseHex(String hex) =>
      Color(int.parse(hex.substring(1), radix: 16) | 0xFF000000);
}

double layerFraction(MapLayerModel layer, double value) {
  final double span = layer.maxValue - layer.minValue;
  if (span <= 0) return 0;
  return ((value - layer.minValue) / span).clamp(0.0, 1.0);
}

String formatTick(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);
