import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'model/weather_model.dart';
import 'model/forecast_model.dart';
import 'widgets/body_daily_detail_widget.dart';
import 'widgets/weather_bottom_nav.dart';

class DailyDetailScreen extends StatelessWidget {
  final WeatherModel weather;

  const DailyDetailScreen({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BaseScreen(
        title: LocaleKeys.dailyDetailTitle,
        showAppBar: false,
        backgroundColorBody: weatherGradientFor(weather.current).first,
        bottomNavigationBar: const WeatherBottomNav(),
        body: BodyDailyDetailWidget(weather: weather),
      ),
    );
  }
}
