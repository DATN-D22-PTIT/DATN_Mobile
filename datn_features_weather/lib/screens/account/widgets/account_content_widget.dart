import '../account_preferences_screen.dart';
import '../account_settings_screen.dart';
import '../account_notifications_screen.dart';
import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../account_activity_screen.dart';
import '../account_password_screen.dart';
import '../account_profile_screen.dart';
import '../model/account_user_model.dart';
import '../repository/account_repositories.dart';
import 'account_menu_widget.dart';
import 'account_profile_card.dart';
import 'account_stat_card.dart';
import 'item_account_menu.dart';

class AccountContentWidget extends StatefulWidget {
  const AccountContentWidget({super.key});

  @override
  State<AccountContentWidget> createState() => _AccountContentWidgetState();
}

class _AccountContentWidgetState extends State<AccountContentWidget> {
  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final AccountUserModel? user =
        context.select((AccountRepositories p) => p.user);
    final bool loggingOut =
        context.select((AccountRepositories p) => p.loggingOut);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 15, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(LocaleKeys.accountTitle,
                      style: OneUiText.accountTitle),
                ),
                IconButton(
                  tooltip: LocaleKeys.notification,
                  icon: const Icon(Icons.notifications_outlined),
                  color: ColorApp.accountAccent,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const AccountNotificationsScreen()),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            AccountProfileCard(user: user),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AccountStatCard(
                    label: LocaleKeys.accountRole,
                    value: user?.roleShortLabel ?? '',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: AccountStatCard(
                    label: LocaleKeys.accountStatus,
                    value: user?.statusLabel ?? '',
                  ),
                ),
              ],
            ),
            SizedBox(height: 18),
            AccountMenuWidget(items: _menuItems(user, loggingOut)),
          ],
        ),
      ),
    );
  }

  List<AccountMenuEntry> _menuItems(AccountUserModel? user, bool loggingOut) {
    return [
      AccountMenuEntry(
        icon: AppSvgs.user,
        iconColor: ColorApp.accountAccent,
        iconBackground: ColorApp.accountIconTealBg,
        title: LocaleKeys.accountMenuProfile,
        subtitle: LocaleKeys.accountMenuProfileDesc,
        onTap: () => _openProfile(user),
      ),
      AccountMenuEntry(
        icon: AppSvgs.lock,
        iconColor: ColorApp.accountIconAmber,
        iconBackground: ColorApp.accountIconAmberBg,
        title: user == null || user.hasPassword
            ? LocaleKeys.accountMenuPassword
            : LocaleKeys.accountPasswordSetTitle,
        subtitle: LocaleKeys.accountMenuPasswordDesc,
        onTap: () => _openPassword(user),
      ),
      AccountMenuEntry(
        icon: AppSvgs.refreshCw,
        iconColor: ColorApp.accountIconBlue,
        iconBackground: ColorApp.accountIconTealBg,
        title: LocaleKeys.accountMenuHistory,
        subtitle: LocaleKeys.accountMenuHistoryDesc,
        onTap: _openActivity,
      ),
      for (final entry in <(String, String, Widget)>[
        (
          PersonalPreferences.instance
              .text('Tùy chọn cá nhân', 'Personal preferences'),
          AppSvgs.sliders,
          const AccountPreferencesScreen()
        ),
        (
          PersonalPreferences.instance
              .text('Cài đặt thông báo', 'Notification settings'),
          AppSvgs.bell,
          const AccountSettingsScreen()
        ),
        (
          PersonalPreferences.instance
              .text('Giờ đi làm / tan làm', 'Commute hours'),
          AppSvgs.clock,
          const AccountSettingsScreen(commute: true)
        ),
      ])
        AccountMenuEntry(
            icon: entry.$2,
            iconColor: ColorApp.accountAccent,
            iconBackground: ColorApp.accountIconTealBg,
            title: entry.$1,
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => entry.$3))),
      AccountMenuEntry(
        icon: AppSvgs.logOut,
        iconColor: ColorApp.accountIconRed,
        iconBackground: ColorApp.accountIconRedBg,
        title: LocaleKeys.accountMenuLogout,
        busy: loggingOut,
        onTap: () => context.read<AccountRepositories>().logout(),
      ),
    ];
  }

  Future<void> _openProfile(AccountUserModel? user) async {
    if (user == null) return;
    final AccountRepositories repo = context.read<AccountRepositories>();
    final AccountUserModel? updated =
        await Navigator.of(context).push<AccountUserModel>(
      MaterialPageRoute(builder: (_) => AccountProfileScreen(user: user)),
    );
    if (updated != null) repo.updateUser(updated);
  }

  Future<void> _openPassword(AccountUserModel? user) async {
    if (user == null) return;
    final AccountRepositories repo = context.read<AccountRepositories>();
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
          builder: (_) => AccountPasswordScreen(hasPassword: user.hasPassword)),
    );
    // Đặt mật khẩu lần đầu: tải lại hồ sơ để hasPassword = true.
    if (changed == true) await repo.refreshUser();
  }

  void _openActivity() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AccountActivityScreen()),
    );
  }
}
