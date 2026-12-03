import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_selection_model.dart';
import '../model/map_weather_model.dart';

class MapCalloutWidget extends StatelessWidget {
  final MapSelectionModel selection;

  final String? timeLabel;

  const MapCalloutWidget({super.key, required this.selection, this.timeLabel});

  static const double width = 160;
  static const double pinSize = 26;

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: width,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 7),
            decoration: BoxDecoration(
              color: ColorApp.white,
              borderRadius: BorderRadius.circular(13),
              boxShadow: const [
                BoxShadow(
                    color: ColorApp.mapShadow,
                    blurRadius: 16,
                    offset: Offset(0, 6)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        selection.title,
                        style: OneUiText.mapCalloutTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (timeLabel != null)
                      Text(' · $timeLabel', style: OneUiText.mapCalloutTitle),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.thermostat,
                        size: 14, color: ColorApp.mapAccent),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        selection.loading
                            ? LocaleKeys.loading
                            : formatCalloutLine(selection.metrics),
                        style: OneUiText.mapCalloutValue,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Icon(Icons.location_on_outlined,
              size: pinSize, color: ColorApp.mapAccent),
        ],
      ),
    );
  }
}
