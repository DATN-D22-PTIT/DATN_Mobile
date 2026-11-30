import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/account_activity_model.dart';

/// Icon + màu theo loại hành động; thất bại dùng màu đỏ.
class AccountActivityVisual {
  final String icon;
  final Color color;
  final Color background;

  const AccountActivityVisual(this.icon, this.color, this.background);

  factory AccountActivityVisual.of(AccountActivityModel item) {
    final String icon = switch (item.action) {
      'LOGIN' => AppSvgs.logIn,
      'LOGOUT' => AppSvgs.logOut,
      'REGISTER' => AppSvgs.userPlus,
      'PASSWORD_CHANGE' => AppSvgs.lock,
      'PROFILE_UPDATE' => AppSvgs.edit,
      _ => AppSvgs.userCheck,
    };
    if (item.failed) {
      return AccountActivityVisual(
          icon, ColorApp.accountIconRed, ColorApp.accountIconRedBg);
    }
    return switch (item.action) {
      'LOGIN' || 'REGISTER' => AccountActivityVisual(
          icon, ColorApp.accountAccent, ColorApp.accountPopupIconBg),
      'PASSWORD_CHANGE' => AccountActivityVisual(
          icon, ColorApp.accountIconAmber, ColorApp.accountIconAmberBg),
      'PROFILE_UPDATE' => AccountActivityVisual(
          icon, ColorApp.accountIconBlue, ColorApp.accountIconTealBg),
      _ => AccountActivityVisual(
          icon, ColorApp.accountTextMuted, ColorApp.accountFieldDisabledBg),
    };
  }
}

/// Nhãn kết quả Thành công / Thất bại.
class AccountResultPill extends StatelessWidget {
  final bool failed;

  const AccountResultPill({super.key, required this.failed});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: failed ? ColorApp.accountIconRedBg : ColorApp.accountSuccessBg,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Text(
        failed
            ? LocaleKeys.accountResultFailure
            : LocaleKeys.accountResultSuccess,
        style:
            failed ? OneUiText.accountPillError : OneUiText.accountPillSuccess,
      ),
    );
  }
}

class ItemAccountActivity extends StatelessWidget {
  final AccountActivityModel item;
  final VoidCallback onTap;

  const ItemAccountActivity(
      {super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final AccountActivityVisual v = AccountActivityVisual.of(item);
    final String summary = item.summary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        child: Row(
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
            // Hai hàng: tiêu đề / giờ thẳng baseline; mô tả / nhãn kết quả thẳng tâm.
            Expanded(
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          item.actionLabel,
                          style: OneUiText.accountItemTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(_time(item.createdAt),
                          style: OneUiText.accountItemTime),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          summary,
                          style: OneUiText.accountItemSub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AccountResultPill(failed: item.failed),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _time(DateTime? t) => t == null
      ? '-'
      : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
