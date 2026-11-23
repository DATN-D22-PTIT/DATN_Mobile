import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Đầu các màn con của Tài khoản: nút quay lại tròn + tiêu đề + mô tả ngắn.
class AccountSubHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AccountSubHeader(
      {super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Row(
        children: [
          Material(
            color: ColorApp.white,
            shape: const CircleBorder(
                side: BorderSide(color: ColorApp.accountBorder)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).maybePop(),
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Center(
                  child: AppSvgIcon(
                    AppSvgs.chevronLeft,
                    size: 20,
                    color: ColorApp.accountTextPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: OneUiText.accountSubTitle),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: OneUiText.accountSubCaption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
