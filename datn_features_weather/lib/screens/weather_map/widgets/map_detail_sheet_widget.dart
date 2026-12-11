import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_selection_model.dart';
import '../model/map_metric.dart';
import '../model/map_simulation_model.dart';
import '../model/map_weather_model.dart';
import 'item_map_metric.dart';
import 'map_commute_outlook_widget.dart';

class MapDetailSheetWidget extends StatelessWidget {
  final MapSelectionModel selection;
  final VoidCallback onClose;

  final DateTime? forecastAt;

  final Widget? timeline;

  /// Khác null = đang mô phỏng (sửa thông số / chạy / xem kết quả).
  final MapSimulationModel? simulation;
  final SimulationPhase simPhase;
  final SimulationParamSpec Function(SimulationParam)? specOf;

  /// Giờ kết quả đang xem (chỉ ở giai đoạn kết quả).
  final SimulationHourModel? simHour;

  /// Ghi chú khi lớp bản đồ đang chọn không có trong kết quả mô phỏng.
  final String? simNote;
  final ValueChanged<SimulationParam>? onEditParam;
  final VoidCallback? onResetSimulation;

  /// Nút cuối bảng (Mô phỏng / Hủy + Bắt đầu / tiến độ / Dừng mô phỏng).
  final Widget? footer;

  const MapDetailSheetWidget({
    super.key,
    required this.selection,
    required this.onClose,
    this.forecastAt,
    this.timeline,
    this.simulation,
    this.simPhase = SimulationPhase.editing,
    this.specOf,
    this.simHour,
    this.simNote,
    this.onEditParam,
    this.onResetSimulation,
    this.footer,
  });

  bool get _editing => simulation != null && simPhase != SimulationPhase.result;

  static const double _bottomGap = 17;

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final double inset = MediaQuery.paddingOf(context).bottom;
    final double bottomGap = inset > _bottomGap ? inset : _bottomGap;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: ColorApp.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
                color: ColorApp.mapShadow,
                blurRadius: 34,
                offset: Offset(0, 16)),
          ],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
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
                if (timeline != null) ...[
                  const SizedBox(height: 10),
                  timeline!
                ],
                const SizedBox(height: 8),
                _buildMetaLine(),
                const SizedBox(height: 12),
                const Divider(
                    height: 1, thickness: 1, color: ColorApp.mapDivider),
                ..._buildBody(),
                if (selection.provinceCode != null && simulation == null)
                  MapCommuteOutlookWidget(regionCode: selection.provinceCode!),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final String? subtitle =
        selection.kind == MapSelectionKind.province ? null : selection.subtitle;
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

  Widget _buildMetaLine() {
    final MapSimulationModel? sim = simulation;
    if (sim == null) {
      return Text(
        formatDataLine(selection.observedAt, selection.source,
            forecastAt: forecastAt),
        style: OneUiText.mapSheetMeta,
      );
    }
    final SimulationHourModel? hour = simHour;
    if (hour != null) {
      return Text(
        '${LocaleKeys.mapSimResultHint} · ${formatHour(hour.time)} '
        '${hour.time.day}/${hour.time.month}'
        '${simNote == null ? '' : ' · $simNote'}',
        style: OneUiText.mapSimHint,
      );
    }
    final bool canEdit = simPhase == SimulationPhase.editing;
    return Row(
      children: [
        Expanded(
          child: Text(
            LocaleKeys.mapSimulationHint,
            style: OneUiText.mapSimHint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (canEdit && sim.hasChanges)
          GestureDetector(
            onTap: onResetSimulation,
            behavior: HitTestBehavior.opaque,
            child: Text(LocaleKeys.mapSimulationReset,
                style: OneUiText.mapSimHint),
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
      if (simulation == null) _buildGrid(m) else _buildSimGrid(simulation!),
      if (footer != null) ...[const SizedBox(height: 16), footer!],
    ];
  }

  double? _feelsLike(WeatherMetricsModel m) {
    final MapSimulationModel? sim = simulation;
    if (sim == null) return m.feelsLike;
    final SimulationHourModel? hour = simHour;
    if (hour == null && !sim.hasChanges) return m.feelsLike;
    double? read(SimulationParam p) {
      if (hour != null) return p.resultOf(hour.predicted);
      final double? base = p.baseOf(m);
      final SimulationParamSpec? spec = specOf?.call(p);
      return spec == null ? base : p.applied(base, spec, sim.adjustOf(p));
    }

    return apparentTemperature(
      temp: read(SimulationParam.temp),
      humidity: read(SimulationParam.humidity),
      windKmh: read(SimulationParam.wind),
    );
  }

  Widget _buildCurrent(WeatherMetricsModel m) {
    final double? feelsLike = _feelsLike(m);
    final double? temp = simHour?.predicted.temp ??
        (simulation != null && specOf != null
            ? SimulationParam.temp.applied(
                m.temp,
                specOf!(SimulationParam.temp),
                simulation!.adjustOf(SimulationParam.temp))
            : m.temp);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(formatTempDegree(temp), style: OneUiText.mapSheetTemperature),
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
                if (feelsLike != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${LocaleKeys.mapFeelsLike} ${formatTempDegree(feelsLike)}',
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

  static List<({MapMetric param, IconData icon, Color color})> _tiles = [
    (
      param: MapMetric.temp,
      icon: Icons.thermostat,
      color: ColorApp.mapIconBlue
    ),
    (
      param: MapMetric.humidity,
      icon: Icons.water_drop_outlined,
      color: ColorApp.mapAccent
    ),
    (param: MapMetric.wind, icon: Icons.air, color: ColorApp.mapTextMuted),
    (
      param: MapMetric.uv,
      icon: Icons.wb_sunny_outlined,
      color: ColorApp.mapIconAmber
    ),
    (
      param: MapMetric.pressure,
      icon: Icons.speed,
      color: ColorApp.mapTextMuted
    ),
    (param: MapMetric.rain, icon: Icons.grain, color: ColorApp.mapIconBlue),
  ];

  Widget _buildGrid(WeatherMetricsModel m) {
    final List<Widget> items = [
      for (final t in _tiles) _buildTile(m, t.param, t.icon, t.color),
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

  Widget _buildTile(
      WeatherMetricsModel m, MapMetric p, IconData icon, Color color) {
    final String label =
        p == MapMetric.wind ? windLabel(m.windDirection) : p.label;
    return ItemMapMetric(
      icon: icon,
      iconColor: color,
      label: label,
      value: p.formatValue(p.valueOf(m)),
    );
  }

  /// Lưới 6 ô khi mô phỏng: đang sửa = giá trị sau khi chỉnh (chạm để sửa);
  /// kết quả = giá trị dự đoán giờ đang xem, so với gốc của giờ đó.
  Widget _buildSimGrid(MapSimulationModel sim) {
    final List<Widget> items = [
      for (final SimulationParam p in SimulationParam.values)
        _buildSimTile(sim, p),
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

  Widget _buildSimTile(MapSimulationModel sim, SimulationParam p) {
    final SimulationHourModel? hour = simHour;
    if (hour != null) {
      final double? predicted = p.resultOf(hour.predicted);
      final double? baseline = p.resultOf(hour.baseline);
      final double? diff =
          predicted != null && baseline != null ? predicted - baseline : null;
      final bool changed = diff != null && diff.abs() >= 0.005;
      return ItemMapMetric(
        icon: p.icon,
        iconColor: p.color,
        label: p.label,
        value: p.formatValue(predicted),
        delta: changed ? p.formatDiff(diff) : null,
        baseValue: changed ? p.formatBase(baseline) : null,
      );
    }
    final SimulationParamSpec? spec = specOf?.call(p);
    final double adjust = sim.adjustOf(p);
    final double? base = p.baseOf(sim.base);
    final ValueChanged<SimulationParam>? onEdit = onEditParam;
    final bool canEdit = _editing &&
        simPhase == SimulationPhase.editing &&
        onEdit != null &&
        spec != null;
    return ItemMapMetric(
      icon: p.icon,
      iconColor: p.color,
      label: p.label,
      value: p.formatValue(spec == null ? base : p.applied(base, spec, adjust)),
      onTap: canEdit ? () => onEdit(p) : null,
      delta: adjust == 0 || spec == null ? null : spec.formatAdjust(adjust),
      baseValue: adjust == 0 ? null : p.formatBase(base),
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
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: ColorApp.mapAccent),
            )
          else
            const Icon(Icons.cloud_outlined,
                size: 18, color: ColorApp.mapTextMuted),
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
  if (code == 0)
    return day ? Icons.wb_sunny_outlined : Icons.nightlight_outlined;
  if (code == 1 || code == 2)
    return day ? Icons.wb_cloudy_outlined : Icons.cloud_outlined;
  if (code >= 95 || code == 82) return Icons.thunderstorm_outlined;
  if ((code >= 51 && code <= 67) || code == 80 || code == 81)
    return Icons.grain;
  return Icons.cloud_outlined;
}
