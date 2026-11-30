import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repository/splash_repositories.dart';
import 'service/splash_service.dart';
import 'widgets/body_splash_widget.dart';

/// Màn Khởi động: màn đầu tiên của app, xác minh phiên đăng nhập với backend rồi
/// chuyển sang Đăng nhập hoặc Dự báo.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SplashRepositories(SplashService(_dio)),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: BaseScreen(
          title: LocaleKeys.splashTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.authBgTop,
          body: const BodySplashWidget(),
        ),
      ),
    );
  }
}
