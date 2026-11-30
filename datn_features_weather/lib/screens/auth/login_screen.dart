import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repository/auth_repositories.dart';
import 'service/auth_service.dart';
import 'widgets/body_login_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => AuthRepositories(AuthService(_dio))),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: BaseScreen(
          title: LocaleKeys.authLoginTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.authBgTop,
          body: const BodyLoginWidget(),
        ),
      ),
    );
  }
}
