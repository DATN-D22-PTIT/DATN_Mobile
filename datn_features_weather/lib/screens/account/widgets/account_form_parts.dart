import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Nhãn nhóm viết hoa có icon (THÔNG TIN CÁ NHÂN, VAI TRÒ HỆ THỐNG...).
class AccountSectionLabel extends StatelessWidget {
  final String icon;
  final String text;

  const AccountSectionLabel(
      {super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Row(
      children: [
        AppSvgIcon(icon, size: 14, color: ColorApp.accountTextMuted),
        const SizedBox(width: 6),
        Text(text, style: OneUiText.accountSectionLabel),
      ],
    );
  }
}

/// Nút chính 50px của màn con; [onTap] null = mờ (chưa đủ điều kiện).
class AccountPrimaryButton extends StatelessWidget {
  final String label;
  final String icon;
  final VoidCallback? onTap;

  const AccountPrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final bool enabled = onTap != null;
    return Material(
      color: enabled ? ColorApp.accountAccent : ColorApp.accountButtonDisabled,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (enabled) ...[
                AppSvgIcon(icon, size: 16, color: ColorApp.white),
                const SizedBox(width: 8),
              ],
              Text(label, style: OneUiText.accountButton),
            ],
          ),
        ),
      ),
    );
  }
}

/// Khối thông báo nền nhạt có icon (ghi chú đổi mật khẩu, đặt mật khẩu lần đầu).
class AccountNoteBox extends StatelessWidget {
  final String text;
  final bool accent;

  const AccountNoteBox({super.key, required this.text, this.accent = false});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: accent
            ? ColorApp.accountPopupIconBg
            : ColorApp.accountFieldDisabledBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: AppSvgIcon(
              AppSvgs.info,
              size: 16,
              color:
                  accent ? ColorApp.accountAccent : ColorApp.accountTextMuted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: accent ? OneUiText.accountInfo : OneUiText.accountNote,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lỗi chung của form (sai mật khẩu hiện tại, mất mạng...), hiện phía trên nút.
class AccountFormError extends StatelessWidget {
  final String? message;

  const AccountFormError({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    if (message == null || message!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(message!,
          style: OneUiText.accountFormError, textAlign: TextAlign.center),
    );
  }
}

/// Hàng phụ cố định 44px dưới nút chính (Hủy thay đổi / gợi ý), để nút chính
/// của mọi màn con nằm cùng vị trí.
class AccountBottomLine extends StatelessWidget {
  final Widget? child;

  const AccountBottomLine({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SizedBox(height: 44, child: Center(child: child));
  }
}
