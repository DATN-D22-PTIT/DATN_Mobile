import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import '../model/map_advisory_model.dart';

/// Một tỉnh cùng cây cảnh báo con; dùng icon theo loại như ADVISORY_TYPES của web.
class ItemMapAdvisory extends StatelessWidget {
  final List<MapAdvisoryModel> items;
  final bool expanded;
  final VoidCallback onToggle;
  const ItemMapAdvisory(
      {super.key,
      required this.items,
      required this.expanded,
      required this.onToggle});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final first = items.first;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(
          expanded: expanded,
          button: true,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(children: [
                  Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                          color: _background(first),
                          borderRadius: BorderRadius.circular(9)),
                      child: MapWebIcon(
                          MapWebIcons.advisoriesByType[first.type] ??
                              MapWebIcons.warning,
                          color: _color(first),
                          size: 18)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(first.regionName, style: OneUiText.mapAlertRegion),
                        const SizedBox(height: 2),
                        Text(first.title, style: OneUiText.mapAlertSubtitle),
                      ])),
                  const SizedBox(width: 8),
                  MapWebIcon(
                      expanded
                          ? MapWebIcons.chevronUp
                          : MapWebIcons.chevronDown,
                      color: ColorApp.mapTextMuted,
                      size: 14),
                ])),
          )),
      if (expanded)
        Padding(
            padding: const EdgeInsets.only(left: 44, bottom: 12),
            child: Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: const BoxDecoration(
                  border: Border(
                      left: BorderSide(
                          color: ColorApp.mapAlertHandle, width: 2))),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final item in items)
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.title,
                                    style: OneUiText.mapAlertSubtitle
                                        .copyWith(color: _color(item))),
                                if (item.from != null)
                                  Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Text(_range(item),
                                          style: OneUiText.mapAlertMeta)),
                              ])),
                  ]),
            )),
      const Divider(height: 1, thickness: .7, color: ColorApp.mapDivider),
    ]);
  }

  Color _color(MapAdvisoryModel item) => switch (item.level) {
        'DANGER' => ColorApp.mapAlertDanger,
        'WARNING' => ColorApp.mapAlertWarning,
        _ => ColorApp.mapAlertInfo,
      };
  Color _background(MapAdvisoryModel item) => switch (item.level) {
        'DANGER' => ColorApp.mapAlertDangerBg,
        'WARNING' => ColorApp.mapAlertWarningBg,
        _ => ColorApp.mapAlertInfoBg,
      };
  String _range(MapAdvisoryModel item) {
    String format(DateTime date) =>
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return '${format(item.from!)}${item.to == null ? '' : ' – ${format(item.to!)}'}';
  }
}
