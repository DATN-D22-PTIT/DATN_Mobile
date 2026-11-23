import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_selection_model.dart';
import '../model/map_simulation_model.dart';
import '../model/map_weather_model.dart';
import 'item_map_metric.dart';
import 'map_commute_outlook_widget.dart';

class MapDetailSheetWidget extends StatelessWidget {
  final MapSelectionModel selection;
  final VoidCallback onClose;

  final DateTime? forecastAt;

  final Widget? timeline;

  /// Khác null = đang ở chế độ mô phỏng (ô thông số sửa được).
  final MapSimulationModel? simulation;
  final ValueChanged<SimulationParam>? onEditParam;
  final VoidCallback? onResetSimulation;

  /// Nút cuối bảng (Mô phỏng / Hủy + Bắt đầu), chỉ hiện khi nơi chọn có số liệu.
  final Widget? footer;

  const MapDetailSheetWidget({
    super.key,
    required this.selection,
    required this.onClose,
    this.forecastAt,
    this.timeline,
    this.simulation,
    this.onEditParam,
    this.onResetSimulation,
    this.footer,
  });

  static const double _bottomGap = 17;

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final double inset = MediaQuery.paddingOf(context).bottom;
    final double bottomGap = inset > _bottomGap ? inset : _bottomGap;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: ColorApp.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
                color: ColorApp.mapShadow,
                blurRadius: 34,
                offset: Offset(0, 16)),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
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
              SizedBox(height: 8),
              _buildHeader(),
              if (timeline != null) ...[SizedBox(height: 10), timeline!],
              SizedBox(height: 8),
              _buildMetaLine(),
              SizedBox(height: 12),
              Divider(height: 1, thickness: 1, color: ColorApp.mapDivider),
              ..._buildBody(),
              if (selection.provinceCode != null && simulation == null)
                MapCommuteOutlookWidget(regionCode: selection.provinceCode!),
            ],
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
                SizedBox(height: 2),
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
          customBorder: CircleBorder(),
          child: Padding(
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
        if (sim.hasChanges)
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
      Divider(height: 1, thickness: 1, color: ColorApp.mapDivider),
      SizedBox(height: 13),
      _buildGrid(m),
      if (footer != null) ...[SizedBox(height: 16), footer!],
    ];
  }

  Widget _buildCurrent(WeatherMetricsModel m) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(formatTempDegree(m.temp), style: OneUiText.mapSheetTemperature),
          SizedBox(width: 18),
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
                if (m.feelsLike != null) ...[
                  SizedBox(height: 6),
                  Text(
                    '${LocaleKeys.mapFeelsLike} ${formatTempDegree(m.feelsLike)}',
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

  static List<({SimulationParam param, IconData icon, Color color})> _tiles = [
    (
      param: SimulationParam.temp,
      icon: Icons.thermostat,
      color: ColorApp.mapIconBlue
    ),
    (
      param: SimulationParam.humidity,
      icon: Icons.water_drop_outlined,
      color: ColorApp.mapAccent
    ),
    (
      param: SimulationParam.wind,
      icon: Icons.air,
      color: ColorApp.mapTextMuted
    ),
    (
      param: SimulationParam.uv,
      icon: Icons.wb_sunny_outlined,
      color: ColorApp.mapIconAmber
    ),
    (
      param: SimulationParam.pressure,
      icon: Icons.speed,
      color: ColorApp.mapTextMuted
    ),
    (
      param: SimulationParam.rain,
      icon: Icons.grain,
      color: ColorApp.mapIconBlue
    ),
  ];

  Widget _buildGrid(WeatherMetricsModel m) {
    final List<Widget> items = [
      for (final t in _tiles) _buildTile(m, t.param, t.icon, t.color),
    ];
    return Column(
      children: [
        for (int row = 0; row < items.length; row += 2) ...[
          if (row > 0) SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: items[row]),
              SizedBox(width: 9),
              Expanded(child: items[row + 1]),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildTile(
      WeatherMetricsModel m, SimulationParam p, IconData icon, Color color) {
    final String label =
        p == SimulationParam.wind ? windLabel(m.windDirection) : p.label;
    final MapSimulationModel? sim = simulation;
    if (sim == null) {
      return ItemMapMetric(
        icon: icon,
        iconColor: color,
        label: label,
        value: p.formatValue(p.baseOf(m)),
      );
    }
    final double? delta = sim.deltaOf(p);
    final double? base = sim.baseOf(p);
    final ValueChanged<SimulationParam>? onEdit = onEditParam;
    return ItemMapMetric(
      icon: icon,
      iconColor: color,
      label: label,
      value: p.formatValue(sim.valueOf(p)),
      onTap: base == null || onEdit == null ? null : () => onEdit(p),
      delta: delta == null ? null : p.formatDelta(delta),
      baseValue: delta == null || base == null ? null : p.withUnit(base),
    );
  }

  Widget _buildMessage(String text, {bool loading = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          if (loading)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: ColorApp.mapAccent),
            )
          else
            Icon(Icons.cloud_outlined, size: 18, color: ColorApp.mapTextMuted),
          SizedBox(width: 10),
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
