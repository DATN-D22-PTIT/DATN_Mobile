import 'package:datn_features_weather/datn_features_weather.dart';
import 'package:datn_utilities/index.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await PersonalPreferences.instance
      .activateToken(await TokenStorage.accessToken());
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SessionManager.onSessionEnded = _openLogin;
  runApp(DatnWeatherApp());
}

/// Phiên kết thúc ở bất kỳ đâu (403 làm mới thất bại / 401 / đăng xuất): xoá
/// toàn bộ stack, về màn Đăng nhập.
void _openLogin(bool expired) {
  if (expired) {
    SessionManager.messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(LocaleKeys.authSessionExpired, style: OneUiText.toast),
      ),
    );
  }
  SessionManager.navigatorKey.currentState?.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => LoginScreen()),
    (_) => false,
  );
}

class DatnWeatherApp extends StatelessWidget {
  const DatnWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return ListenableBuilder(
        listenable: PersonalPreferences.instance,
        builder: (context, _) => MaterialApp(
              title: LocaleKeys.appName,
              debugShowCheckedModeBanner: false,
              locale: Locale(PersonalPreferences.instance.language),
              supportedLocales: const [Locale('vi'), Locale('en')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              navigatorKey: SessionManager.navigatorKey,
              scaffoldMessengerKey: SessionManager.messengerKey,
              theme: ThemeData(
                useMaterial3: false,
                fontFamily: OneUiText.fontFamily,
                scaffoldBackgroundColor: ColorApp.backgroundDefault,
                // Toast chung: nổi, bo góc, nền xanh ngọc đậm, chữ trắng dễ đọc.
                snackBarTheme: SnackBarThemeData(
                  backgroundColor: ColorApp.toastBackground,
                  contentTextStyle: OneUiText.toast,
                  behavior: SnackBarBehavior.floating,
                  elevation: 4,
                  insetPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              // Bắt buộc đăng nhập: màn Khởi động xác minh phiên (refresh nếu cần) rồi mới
              // chuyển sang Đăng nhập hoặc Dự báo.
              home: SplashScreen(),
              builder: (context, child) => PreferencesScope(child: child!),
            ));
  }
}
