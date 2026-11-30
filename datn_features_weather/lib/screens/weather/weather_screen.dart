import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repository/weather_repositories.dart';
import 'service/weather_service.dart';
import 'widgets/body_weather_widget.dart';
import 'widgets/weather_bottom_nav.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WeatherRepositories(WeatherService(_dio)),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: BaseScreen(
          title: LocaleKeys.appName,
          showAppBar: false,
          backgroundColorBody: ColorApp.weatherGradientTop,
          bottomNavigationBar: const WeatherBottomNav(),
          body: const BodyWeatherWidget(),
        ),
      ),
    );
  }
}
