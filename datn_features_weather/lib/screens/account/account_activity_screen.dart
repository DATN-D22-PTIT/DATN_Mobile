import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repository/account_activity_repositories.dart';
import 'service/account_service.dart';
import 'widgets/body_account_activity_widget.dart';

/// Lịch sử hoạt động của tài khoản (UC6.6).
class AccountActivityScreen extends StatefulWidget {
  const AccountActivityScreen({super.key});

  @override
  State<AccountActivityScreen> createState() => _AccountActivityScreenState();
}

class _AccountActivityScreenState extends State<AccountActivityScreen> {
  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AccountActivityRepositories(AccountService(_dio)),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: BaseScreen(
          title: LocaleKeys.accountActivityTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.accountBackground,
          body: const BodyAccountActivityWidget(),
        ),
      ),
    );
  }
}
