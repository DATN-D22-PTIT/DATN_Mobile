import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'component/weather_provider.dart';
import 'component/weather_service.dart';
import 'widget/body_weather_widget.dart';
import 'widget/weather_bottom_nav.dart';

/// Màn đầu tiên khi vào app: Dự báo thời tiết theo vị trí hiện tại.
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final Dio _dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(WeatherService(_dio)),
        ),
      ],
      child: const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: BaseScreen(
          title: LocaleKeys.appName,
          showAppBar: false,
          backgroundColorBody: ColorApp.weatherGradientTop,
          bottomNavigationBar: WeatherBottomNav(),
          body: BodyWeatherWidget(),
        ),
      ),
    );
  }
}
