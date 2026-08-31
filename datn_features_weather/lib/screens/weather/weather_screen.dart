import 'package:flutter/material.dart';
import 'package:datn_utilities/index.dart';
import 'repository/weather_repository.dart';
import 'service/weather_service.dart';
import 'widgets/body_weather_widget.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final dio = DioClient.createDio();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WeatherRepository(WeatherService(dio)),
        ),
      ],
      child: const BaseScreen(
        title: "Dự báo thời tiết",
        body: BodyWeatherWidget(),
      ),
    );
  }
}
