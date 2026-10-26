import 'package:datn_features_weather/datn_features_weather.dart';
import 'package:datn_utilities/index.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SessionManager.onSessionEnded = _openLogin;
  runApp(const DatnWeatherApp());
}

/// Phiên kết thúc ở bất kỳ đâu (403 làm mới thất bại / 401 / đăng xuất): xoá
/// toàn bộ stack, về màn Đăng nhập.
void _openLogin(bool expired) {
  if (expired) {
    SessionManager.messengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text(LocaleKeys.authSessionExpired, style: OneUiText.toast),
      ),
    );
  }
  SessionManager.navigatorKey.currentState?.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}

class DatnWeatherApp extends StatelessWidget {
  const DatnWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: LocaleKeys.appName,
      debugShowCheckedModeBanner: false,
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
          insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      // Bắt buộc đăng nhập: màn Khởi động xác minh phiên (refresh nếu cần) rồi mới
      // chuyển sang Đăng nhập hoặc Dự báo.
      home: const SplashScreen(),
    );
  }
}
