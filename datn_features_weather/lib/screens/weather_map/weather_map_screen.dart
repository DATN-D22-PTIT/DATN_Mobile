import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'component/weather_map_provider.dart';
import 'component/weather_map_service.dart';
import 'widget/body_weather_map_widget.dart';

class WeatherMapScreen extends StatefulWidget {
  const WeatherMapScreen({super.key});

  @override
  State<WeatherMapScreen> createState() => _WeatherMapScreenState();
}

class _WeatherMapScreenState extends State<WeatherMapScreen> {
  /// Bản đồ tràn cả dưới thanh trạng thái và thanh điều hướng của máy:
  /// hai thanh trong suốt, icon tối (nền bản đồ sáng).
  /// (`SystemUiOverlayStyle.dark` mặc định tô thanh điều hướng màu đen.)
  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WeatherMapProvider(WeatherMapService(_dio)),
        ),
      ],
      child: const AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlayStyle,
        child: BaseScreen(
          title: LocaleKeys.mapTitle,
          showAppBar: false,
          backgroundColorBody: ColorApp.mapFallbackBackground,
          body: BodyWeatherMapWidget(),
        ),
      ),
    );
  }
}
