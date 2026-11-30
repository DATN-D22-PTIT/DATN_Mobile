import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repository/auth_repositories.dart';
import 'service/auth_service.dart';
import 'widgets/body_register_widget.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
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
          title: LocaleKeys.authRegisterTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.authBgTop,
          body: const BodyRegisterWidget(),
        ),
      ),
    );
  }
}
