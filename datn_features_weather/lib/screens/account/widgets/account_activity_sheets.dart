import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/account_activity_model.dart';
import 'item_account_activity.dart';

const double _factLabelWidth = 96;
const double _diffFieldWidth = 132;

/// Khung bottom sheet chung: tay nắm, tiêu đề, nút đóng.
class _SheetFrame extends StatelessWidget {
  final Widget header;
  final Widget child;

  const _SheetFrame({required this.header, required this.child});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ColorApp.accountBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 12),
            child: Row(
              children: [
                Expanded(child: header),
                Material(
                  color: ColorApp.accountCloseBg,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(
                      width: 34,
                      height: 34,
                      child: Center(
                        child: AppSvgIcon(
                          AppSvgs.close,
                          size: 18,
                          color: ColorApp.accountCloseIcon,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(child: child),
        ],
      ),
    );
  }
}

Future<T?> _show<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ColorApp.white,
    barrierColor: ColorApp.accountScrim,
    constraints:
        BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => child,
  );
}

/// Một lựa chọn trong bảng chọn bộ lọc.
class AccountSheetOption<T> {
  final T value;
  final String label;

  const AccountSheetOption(this.value, this.label);
}

/// Bảng chọn một giá trị (khoảng thời gian / loại hành động); trả về lựa chọn,
/// null khi đóng mà không chọn.
Future<AccountSheetOption<T>?> showAccountOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<AccountSheetOption<T>> options,
  required T selected,
}) {
  return _show<AccountSheetOption<T>>(
    context,
    _SheetFrame(
      header: Text(title, style: OneUiText.accountSheetTitle),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [
          for (final AccountSheetOption<T> o in options)
            Builder(
              builder: (ctx) {
                final bool on = o.value == selected;
                return Material(
                  color: on ? ColorApp.accountBackground : ColorApp.white,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.of(ctx).pop(o),
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              o.label,
                              style: on
                                  ? OneUiText.accountOptionSelected
                                  : OneUiText.accountOptionText,
                            ),
                          ),
                          if (on)
                            const AppSvgIcon(
                              AppSvgs.check,
                              size: 18,
                              color: ColorApp.accountAccent,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    ),
  );
}

/// Chi tiết một dòng nhật ký: thời gian, IP, thiết bị, mã lỗi và bảng trước / sau.
Future<void> showAccountActivityDetail(
    BuildContext context, AccountActivityModel item) {
  final AccountActivityVisual v = AccountActivityVisual.of(item);
  final List<AccountActivityChange> changes = item.changes;
  final List<(String, String)> facts = [
    (LocaleKeys.accountFactTime, _dateTime(item.createdAt)),
    (LocaleKeys.accountFactIp, item.ipAddress ?? '-'),
    if (item.deviceLabel != null)
      (LocaleKeys.accountFactDevice, item.deviceLabel!),
    if (item.failureReason != null)
      (LocaleKeys.accountFactError, item.failureReason!),
  ];
  return _show<void>(
    context,
    _SheetFrame(
      header: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: v.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: AppSvgIcon(v.icon, size: 18, color: v.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.actionLabel, style: OneUiText.accountSheetTitle),
                const SizedBox(height: 4),
                AccountResultPill(failed: item.failed),
              ],
            ),
          ),
        ],
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        children: [
          for (final (String, String) f in facts)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _factLabelWidth,
                    child: Text(f.$1, style: OneUiText.accountFactLabel),
                  ),
                  Expanded(
                      child: Text(f.$2, style: OneUiText.accountFactValue)),
                ],
              ),
            ),
          const Divider(height: 1, thickness: 1, color: ColorApp.accountDivider),
          const SizedBox(height: 16),
          Text(LocaleKeys.accountDiffTitle, style: OneUiText.accountGroupLabel),
          const SizedBox(height: 10),
          if (changes.isEmpty)
            Text(LocaleKeys.accountDiffNone, style: OneUiText.accountHelper)
          else
            _buildDiff(changes),
          const SizedBox(height: 20),
          Builder(
            builder: (ctx) => Material(
              color: ColorApp.accountFieldDisabledBg,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(ctx).pop(),
                child: SizedBox(
                  height: 50,
                  child: Center(
                    child: Text(LocaleKeys.accountClose,
                        style: OneUiText.accountCloseButton),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildDiff(List<AccountActivityChange> changes) {
  BorderSide line = const BorderSide(color: ColorApp.accountDivider);
  TableRow row(List<Widget> cells, {Color? background}) => TableRow(
        decoration: BoxDecoration(color: background, border: Border(top: line)),
        children: [
          for (final Widget c in cells)
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                child: c),
        ],
      );
  return Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: ColorApp.accountBorder),
    ),
    child: Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      // Cột tên trường đủ rộng cho "Cách đăng nhập", "Đặt mật khẩu lần đầu" trên một dòng.
      columnWidths: const {
        0: FixedColumnWidth(_diffFieldWidth),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1.3),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(color: ColorApp.accountTableHeadBg),
          children: [
            for (final String h in [
              LocaleKeys.accountDiffField,
              LocaleKeys.accountDiffBefore,
              LocaleKeys.accountDiffAfter,
            ])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Text(h, style: OneUiText.accountDiffHead),
              ),
          ],
        ),
        for (final AccountActivityChange c in changes)
          row([
            Text(c.field, style: OneUiText.accountDiffField),
            Text(c.before ?? '-', style: OneUiText.accountDiffBefore),
            Text(
              c.after ?? '-',
              style: c.changed
                  ? OneUiText.accountDiffAfter
                  : OneUiText.accountDiffField,
            ),
          ]),
      ],
    ),
  );
}

String _dateTime(DateTime? t) {
  if (t == null) return '-';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)}/${t.year} ${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
}
