import 'package:datn_features_weather/datn_features_weather.dart';
import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const DatnWeatherApp());
}

class DatnWeatherApp extends StatelessWidget {
  const DatnWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: LocaleKeys.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        fontFamily: OneUiText.fontFamily,
        scaffoldBackgroundColor: ColorApp.backgroundDefault,
      ),
      home: const WeatherScreen(),
    );
  }
}
