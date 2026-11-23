import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_config_model.dart';

class MapLayerPopupWidget extends StatelessWidget {
  final List<MapLayerModel> layers;
  final String selectedKey;
  final ValueChanged<String> onSelect;

  const MapLayerPopupWidget({
    super.key,
    required this.layers,
    required this.selectedKey,
    required this.onSelect,
  });

  static const Map<String, IconData> _icons = {
    'temp': Icons.wb_sunny_outlined,
    'cloud': Icons.cloud_outlined,
    'wind': Icons.air,
    'rain': Icons.grain,
    'thunder': Icons.thunderstorm_outlined,
    'uv': Icons.wb_sunny_outlined,
  };

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      width: 150,
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 14),
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: ColorApp.mapShadow, blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (int i = 0; i < layers.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _buildItem(layers[i]),
          ],
        ]),
      ),
    );
  }

  Widget _buildItem(MapLayerModel layer) {
    final bool active = layer.key == selectedKey;
    return Material(
      color: active ? ColorApp.mapAccent : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => onSelect(layer.key),
        child: SizedBox(
          height: 36,
          child: Row(
            children: [
              const SizedBox(width: 10),
              Icon(
                _icons[layer.key] ?? Icons.layers_outlined,
                size: 18,
                color: active ? ColorApp.white : ColorApp.mapTextMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  layer.label,
                  style: active
                      ? OneUiText.mapLayerItemActive
                      : OneUiText.mapLayerItem,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
