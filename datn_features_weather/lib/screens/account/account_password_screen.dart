import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repository/account_password_repositories.dart';
import 'service/account_service.dart';
import 'widgets/body_account_password_widget.dart';

/// Đổi mật khẩu / Đặt mật khẩu lần đầu (UC6.2). Xong `pop(true)` để màn Tài
/// khoản tải lại hồ sơ (hasPassword).
class AccountPasswordScreen extends StatefulWidget {
  final bool hasPassword;

  const AccountPasswordScreen({super.key, required this.hasPassword});

  @override
  State<AccountPasswordScreen> createState() => _AccountPasswordScreenState();
}

class _AccountPasswordScreenState extends State<AccountPasswordScreen> {
  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AccountPasswordRepositories(
            AccountService(_dio),
            hasPassword: widget.hasPassword,
          ),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: BaseScreen(
          title: widget.hasPassword
              ? LocaleKeys.accountPasswordTitle
              : LocaleKeys.accountPasswordSetTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.accountBackground,
          body: const BodyAccountPasswordWidget(),
        ),
      ),
    );
  }
}
