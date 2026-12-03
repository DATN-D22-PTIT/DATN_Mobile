import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_simulation_model.dart';
import '../repository/weather_map_repositories.dart';
import 'map_action_button.dart';

/// Cuối bảng chi tiết, theo giai đoạn mô phỏng:
/// - chưa mô phỏng: "Mô phỏng";
/// - đang sửa: (banner lý do không chạy được) + vùng áp dụng + "Hủy" / "Bắt đầu";
/// - đang gửi / chạy: thẻ tiến độ + "Dừng mô phỏng";
/// - thất bại: thẻ lỗi + "Dừng" / "Thử lại";
/// - kết quả: "Dừng mô phỏng".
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
    final SimulationPhase phase =
        context.select((WeatherMapRepositories p) => p.simPhase);
    return switch (phase) {
      SimulationPhase.editing ||
      SimulationPhase.checking =>
        const _EditActions(),
      SimulationPhase.running => const _RunningActions(),
      SimulationPhase.failed => const _FailedActions(),
      SimulationPhase.result => MapActionButton(
          label: LocaleKeys.mapSimStop,
          icon: Icons.stop_rounded,
          onTap: repo.cancelSimulation,
        ),
    };
  }
}

class _EditActions extends StatelessWidget {
  const _EditActions();

  @override
  Widget build(BuildContext context) {
    final WeatherMapRepositories repo = context.read<WeatherMapRepositories>();
    final bool hasChanges = context.select(
        (WeatherMapRepositories p) => p.simulation?.hasChanges ?? false);
    final bool checking = context.select(
        (WeatherMapRepositories p) => p.simPhase == SimulationPhase.checking);
    final String? unavailable =
        context.select((WeatherMapRepositories p) => p.simUnavailable);
    final String place = context
        .select((WeatherMapRepositories p) => p.simulationProvinceName ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (unavailable != null) ...[
          _Banner(
            icon: Icons.info_outline,
            text: unavailable,
            color: ColorApp.mapSimWarn,
            background: ColorApp.mapSimWarnBg,
            border: ColorApp.mapSimWarnBorder,
          ),
          const SizedBox(height: 10),
        ],
        Text(
          hasChanges
              ? LocaleKeys.mapSimulationArea(place)
              : LocaleKeys.mapSimulationNoChange,
          style: OneUiText.mapSimStatusText,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 120,
              child: MapActionButton(
                label: LocaleKeys.mapSimulationCancel,
                primary: false,
                onTap: repo.cancelSimulation,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MapActionButton(
                label: checking
                    ? LocaleKeys.mapSimChecking
                    : LocaleKeys.mapSimulationStart,
                icon: Icons.play_arrow_outlined,
                busy: checking,
                onTap: hasChanges && unavailable == null
                    ? repo.startSimulation
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RunningActions extends StatelessWidget {
  const _RunningActions();

  @override
  Widget build(BuildContext context) {
    final SimulationSessionModel? session =
        context.select((WeatherMapRepositories p) => p.simSession);
    final bool queued = session?.isQueued ?? true;
    final int progress = session?.progress ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: ColorApp.mapSimRunningBg,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: ColorApp.mapAccent),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      queued
                          ? LocaleKeys.mapSimQueued
                          : LocaleKeys.mapSimRunning(progress),
                      style: OneUiText.mapSimStatusTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                child: LinearProgressIndicator(
                  value: queued ? null : progress / 100,
                  minHeight: 6,
                  color: ColorApp.mapAccent,
                  backgroundColor: ColorApp.mapTimelineTrack,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MapActionButton(
          label: LocaleKeys.mapSimStop,
          primary: false,
          icon: Icons.stop_rounded,
          onTap: context.read<WeatherMapRepositories>().cancelSimulation,
        ),
      ],
    );
  }
}

class _FailedActions extends StatelessWidget {
  const _FailedActions();

  @override
  Widget build(BuildContext context) {
    final WeatherMapRepositories repo = context.read<WeatherMapRepositories>();
    final String error = context.select(
        (WeatherMapRepositories p) => p.simError ?? LocaleKeys.mapSimFailed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Banner(
          icon: Icons.error_outline,
          title: LocaleKeys.mapSimFailed,
          text: error,
          color: ColorApp.mapSimError,
          background: ColorApp.mapSimErrorBg,
          border: ColorApp.mapSimErrorBg,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            SizedBox(
              width: 120,
              child: MapActionButton(
                label: LocaleKeys.mapSimulationCancel,
                primary: false,
                onTap: repo.backToSimulationEdit,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MapActionButton(
                label: LocaleKeys.mapSimRetry,
                icon: Icons.refresh,
                onTap: repo.startSimulation,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  final IconData icon;
  final String? title;
  final String text;
  final Color color;
  final Color background;
  final Color border;

  const _Banner({
    required this.icon,
    required this.text,
    required this.color,
    required this.background,
    required this.border,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 12, 9),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(title!,
                      style:
                          OneUiText.mapSimStatusTitle.copyWith(color: color)),
                  const SizedBox(height: 2),
                ],
                Text(text,
                    style: OneUiText.mapSimWarnText.copyWith(color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
