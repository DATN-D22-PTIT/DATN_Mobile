import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Bộ lọc theo frame Figma; tự xuống dòng khi cỡ chữ lớn hoặc màn hẹp.
class MapAdvisoryFilterWidget extends StatelessWidget {
  final bool todayOnly, dangerOnly;
  final ValueChanged<bool> onTodayChanged, onDangerChanged;
  const MapAdvisoryFilterWidget(
      {super.key,
      required this.todayOnly,
      required this.dangerOnly,
      required this.onTodayChanged,
      required this.onDangerChanged});

  @override
  Widget build(BuildContext context) => Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
                width: 190,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    color: ColorApp.mapAlertSegmentBg,
                    borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  _segment(LocaleKeys.mapToday, todayOnly,
                      () => onTodayChanged(true)),
                  _segment(LocaleKeys.mapNext48, !todayOnly,
                      () => onTodayChanged(false)),
                ])),
            Semantics(
                toggled: dangerOnly,
                label: LocaleKeys.mapDangerOnly,
                child: InkWell(
                  onTap: () => onDangerChanged(!dangerOnly),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 34,
                            height: 20,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                                color: dangerOnly
                                    ? ColorApp.mapAccent
                                    : ColorApp.mapAlertSwitchOff,
                                borderRadius: BorderRadius.circular(10)),
                            child: AnimatedAlign(
                                duration: const Duration(milliseconds: 150),
                                alignment: dangerOnly
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                    width: 16,
                                    height: 16,
                                    decoration: const BoxDecoration(
                                        color: ColorApp.white,
                                        shape: BoxShape.circle)))),
                        const SizedBox(width: 7),
                        const Text(LocaleKeys.mapDangerOnly,
                            style: OneUiText.mapAlertFilter),
                      ])),
                )),
          ]);

  Widget _segment(String label, bool selected, VoidCallback onTap) => Expanded(
      child: Semantics(
          selected: selected,
          button: true,
          child: Material(
            color: selected ? ColorApp.white : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(7),
                child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Text(label,
                        textAlign: TextAlign.center,
                        style: OneUiText.mapAlertFilter.copyWith(
                            color: selected
                                ? ColorApp.mapAccent
                                : ColorApp.mapTextMuted,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400)))),
          )));
}
