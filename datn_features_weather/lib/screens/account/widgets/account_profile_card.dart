import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/account_user_model.dart';

class AccountProfileCard extends StatelessWidget {
  final AccountUserModel? user;
  final VoidCallback? onTap;

  const AccountProfileCard({super.key, required this.user, this.onTap});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final AccountUserModel? u = user;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 126,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ColorApp.accountCardTop, ColorApp.accountCardBottom],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 230,
              top: -40,
              child: Container(
                width: 150,
                height: 150,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: ColorApp.accountCardDecor,
                ),
              ),
            ),
            Positioned(left: 20, top: 32, child: _buildAvatar(u)),
            Positioned(
              left: 96,
              top: 36,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    u?.fullName ?? LocaleKeys.accountGuestName,
                    style: OneUiText.accountName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    u?.contact ?? LocaleKeys.accountGuestEmail,
                    style: OneUiText.accountEmail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 11),
                  _buildRolePill(u?.roleLabel ?? LocaleKeys.accountGuestName),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(AccountUserModel? u) {
    final Widget fallback = u == null
        ? const AppSvgIcon(AppSvgs.user, size: 28, color: ColorApp.white)
        : Text(u.initials, style: OneUiText.accountInitials);
    final String? url = u?.avatarUrl;
    return Container(
      width: 62,
      height: 62,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: ColorApp.accountAvatarBg,
      ),
      child: url == null || url.isEmpty
          ? fallback
          : AppNetworkImage(
              url: url,
              width: 62,
              height: 62,
              placeholder: fallback,
            ),
    );
  }

  Widget _buildRolePill(String label) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ColorApp.accountPillBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: OneUiText.accountRolePill),
    );
  }
}
