import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repository/weather_map_repositories.dart';
import 'service/weather_map_service.dart';
import 'widgets/body_weather_map_widget.dart';

class WeatherMapScreen extends StatefulWidget {
  const WeatherMapScreen({super.key});

  @override
  State<WeatherMapScreen> createState() => _WeatherMapScreenState();
}

class _WeatherMapScreenState extends State<WeatherMapScreen> {
  static SystemUiOverlayStyle _overlayStyle = const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );

  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WeatherMapRepositories(WeatherMapService(_dio)),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlayStyle,
        child: BaseScreen(
          title: LocaleKeys.mapTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.mapFallbackBackground,
          body: const BodyWeatherMapWidget(),
        ),
      ),
    );
  }
}
