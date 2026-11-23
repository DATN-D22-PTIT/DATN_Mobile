import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/weather_map_repositories.dart';
import 'map_action_button.dart';

/// Cuối bảng chi tiết: "Mô phỏng" để vào chế độ sửa; đang sửa thì "Hủy" + "Bắt đầu".
class MapSimulationActionsWidget extends StatelessWidget {
  const MapSimulationActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final bool editing =
        context.select((WeatherMapRepositories p) => p.simulation != null);
    final WeatherMapRepositories repo = context.read<WeatherMapRepositories>();
    if (!editing) {
      return MapActionButton(
        label: LocaleKeys.mapSimulate,
        icon: Icons.play_arrow_outlined,
        onTap: repo.startSimulationEdit,
      );
    }
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: MapActionButton(
            label: LocaleKeys.mapSimulationCancel,
            primary: false,
            onTap: repo.cancelSimulation,
          ),
        ),
        SizedBox(width: 12),
        // Khoá tới khi backend có API chạy mô phỏng (đang train model).
        Expanded(
          child: MapActionButton(
            label: LocaleKeys.mapSimulationStart,
            icon: Icons.play_arrow_outlined,
          ),
        ),
      ],
    );
  }
}
