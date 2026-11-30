import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'model/account_user_model.dart';
import 'repository/account_profile_repositories.dart';
import 'service/account_service.dart';
import 'widgets/body_account_profile_widget.dart';

/// Thông tin cá nhân (UC6.1). Lưu xong `pop` trả về hồ sơ mới cho màn Tài khoản.
class AccountProfileScreen extends StatefulWidget {
  final AccountUserModel user;

  const AccountProfileScreen({super.key, required this.user});

  @override
  State<AccountProfileScreen> createState() => _AccountProfileScreenState();
}

class _AccountProfileScreenState extends State<AccountProfileScreen> {
  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              AccountProfileRepositories(AccountService(_dio), widget.user),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: BaseScreen(
          title: LocaleKeys.accountProfileTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.accountBackground,
          body: const BodyAccountProfileWidget(),
        ),
      ),
    );
  }
}
