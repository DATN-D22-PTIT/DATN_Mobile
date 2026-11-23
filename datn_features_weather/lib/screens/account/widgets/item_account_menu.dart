import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class AccountMenuEntry {
  final String icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String? subtitle;
  final bool busy;
  final VoidCallback onTap;

  const AccountMenuEntry({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.busy = false,
  });
}

class ItemAccountMenu extends StatelessWidget {
  final AccountMenuEntry entry;

  const ItemAccountMenu({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return InkWell(
      onTap: entry.busy ? null : entry.onTap,
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            const SizedBox(width: 14),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: entry.iconBackground,
                borderRadius: BorderRadius.circular(11),
              ),
              child: AppSvgIcon(entry.icon, size: 18, color: entry.iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: OneUiText.accountMenuTitle),
                  if (entry.subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(entry.subtitle!, style: OneUiText.accountMenuSubtitle),
                  ],
                ],
              ),
            ),
            if (entry.busy)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ColorApp.accountTextMuted,
                ),
              )
            else
              const AppSvgIcon(
                AppSvgs.chevronRight,
                size: 16,
                color: ColorApp.accountTextMuted,
              ),
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}
