import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import '../repository/weather_map_repositories.dart';
import 'item_map_advisory.dart';
import 'map_advisory_filter_widget.dart';

/// Bảng cảnh báo mobile theo frame Figma, giữ dữ liệu và bộ lọc đồng bộ web.
class MapAdvisorySheetWidget extends StatefulWidget {
  const MapAdvisorySheetWidget({super.key});
  @override
  State<MapAdvisorySheetWidget> createState() => _MapAdvisorySheetWidgetState();
}

class _MapAdvisorySheetWidgetState extends State<MapAdvisorySheetWidget> {
  final Set<String> _expanded = {};

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final data = context.select((WeatherMapRepositories p) => p.advisories);
    final status =
        context.select((WeatherMapRepositories p) => p.statusAdvisories);
    final todayOnly =
        context.select((WeatherMapRepositories p) => p.advisoryTodayOnly);
    final dangerOnly =
        context.select((WeatherMapRepositories p) => p.advisoryDangerOnly);
    final groups = data.groups(todayOnly: todayOnly, dangerOnly: dangerOnly);
    final count =
        groups.values.fold<int>(0, (sum, items) => sum + items.length);
    final updated = data.issuedAt;
    final time = updated == null
        ? ''
        : '${updated.hour.toString().padLeft(2, '0')}:${updated.minute.toString().padLeft(2, '0')}';
    return SizedBox(
        height: MediaQuery.sizeOf(context).height * .65,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: ColorApp.mapAlertHandle,
                          borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 12),
              SizedBox(
                  width: double.infinity,
                  child: Stack(children: [
                    Padding(
                        padding: const EdgeInsets.only(right: 36),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(LocaleKeys.mapAlerts,
                                  style: OneUiText.mapAlertHeading),
                              const SizedBox(height: 3),
                              Text(
                                  '$count ${LocaleKeys.mapAlertCount} ${LocaleKeys.mapAlertActive}${time.isEmpty ? '' : ' · ${LocaleKeys.mapAlertUpdated} $time'}',
                                  style: OneUiText.mapAlertSubtitle),
                            ])),
                    Positioned(
                        right: 0,
                        top: 0,
                        child: Semantics(
                            button: true,
                            label: MaterialLocalizations.of(context)
                                .closeButtonTooltip,
                            child: InkWell(
                                onTap: () => Navigator.of(context).pop(),
                                borderRadius: BorderRadius.circular(20),
                                child: const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: MapWebIcon(MapWebIcons.close,
                                        size: 16,
                                        color: ColorApp.mapTextMuted))))),
                  ])),
              const SizedBox(height: 12),
              MapAdvisoryFilterWidget(
                  todayOnly: todayOnly,
                  dangerOnly: dangerOnly,
                  onTodayChanged: (value) => context
                      .read<WeatherMapRepositories>()
                      .setAdvisoryFilter(todayOnly: value),
                  onDangerChanged: (value) => context
                      .read<WeatherMapRepositories>()
                      .setAdvisoryFilter(dangerOnly: value)),
              const SizedBox(height: 14),
              const Divider(
                  height: 1, thickness: .7, color: ColorApp.mapDivider),
              if (status == Status.loading)
                const LinearProgressIndicator(color: ColorApp.mapAccent),
              if (status == Status.error)
                Row(children: [
                  Expanded(
                      child: Text(LocaleKeys.mapAlertsError,
                          style: OneUiText.mapAlertSubtitle)),
                  TextButton(
                      onPressed:
                          context.read<WeatherMapRepositories>().loadAdvisories,
                      child: Text(LocaleKeys.retry)),
                ]),
              Expanded(
                  child: RefreshIndicator(
                      onRefresh:
                          context.read<WeatherMapRepositories>().loadAdvisories,
                      color: ColorApp.mapAccent,
                      child: ListView(
                          padding: const EdgeInsets.only(top: 2),
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            if (groups.isEmpty &&
                                status != Status.loading &&
                                status != Status.error)
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 24),
                                  child: Text(LocaleKeys.mapAlertsEmpty,
                                      style: OneUiText.mapAlertSubtitle)),
                            for (final entry in groups.entries)
                              ItemMapAdvisory(
                                  items: entry.value,
                                  expanded: _expanded.contains(entry.key),
                                  onToggle: () => setState(() {
                                        _expanded.contains(entry.key)
                                            ? _expanded.remove(entry.key)
                                            : _expanded.add(entry.key);
                                      })),
                            if (updated != null)
                              Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                      '${LocaleKeys.mapAlertUpdated} $time · ${updated.day.toString().padLeft(2, '0')}/${updated.month.toString().padLeft(2, '0')}/${updated.year} · ${LocaleKeys.mapAlertHorizon}',
                                      style: OneUiText.mapAlertMeta)),
                          ]))),
            ]),
          ),
        ));
  }
}
