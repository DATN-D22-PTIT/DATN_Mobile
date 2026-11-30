import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../weather/widgets/weather_bottom_nav.dart';
import 'account_notifications_screen.dart';
import 'repository/account_repositories.dart';
import 'service/account_service.dart';
import 'widgets/body_account_widget.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  static SystemUiOverlayStyle _overlayStyle = const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AccountRepositories(AccountService(_dio)),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlayStyle,
        child: BaseScreen(
          title: LocaleKeys.accountTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.accountBackground,
          bottomNavigationBar:
              const WeatherBottomNav(activeIndex: WeatherBottomNav.accountIndex),
          body: Column(
            children: [
              Builder(
                builder: (context) => AppScreenHeader(
                  title: LocaleKeys.accountTitle,
                  trailing: IconButton(
                    tooltip: LocaleKeys.notification,
                    icon: const Icon(Icons.notifications_outlined),
                    color: ColorApp.white,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const AccountNotificationsScreen()),
                    ),
                  ),
                ),
              ),
              const Expanded(child: BodyAccountWidget()),
            ],
          ),
        ),
      ),
    );
  }
}
