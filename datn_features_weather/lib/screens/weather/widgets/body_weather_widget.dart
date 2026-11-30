import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/weather_repositories.dart';
import '../daily_detail_screen.dart';
import '../hourly_detail_screen.dart';
import '../model/weather_model.dart';
import 'weather_scene.dart';
import 'compare_yesterday_widget.dart';
import 'current_weather_widget.dart';
import 'metric_trend_chart_widget.dart';
import 'daily_forecast_widget.dart';
import 'hourly_forecast_widget.dart';
import 'metric_grid_widget.dart';

class BodyWeatherWidget extends StatefulWidget {
  const BodyWeatherWidget({super.key});

  @override
  State<BodyWeatherWidget> createState() => _BodyWeatherWidgetState();
}

class _BodyWeatherWidgetState extends State<BodyWeatherWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WeatherRepositories>().loadForecast();
    });
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final WeatherModel? weather =
        context.select<WeatherRepositories, WeatherModel?>((p) => p.weather);
    return WeatherScene(
      current: weather?.current,
      child: SafeArea(
        bottom: false,
        child: SelectorBase<WeatherRepositories>(
          selector: (ctx, p) => p.statusWeather,
          contextParrent: context,
          onRepositorySuccess: (repo) =>
              _buildContent(repo as WeatherRepositories),
          onRepositoryNoData: (repo) => Center(
            child: EmptyListIndicator(title: LocaleKeys.noDataWeather),
          ),
          onRepositoryError: (repo) => _buildError(repo as WeatherRepositories),
        ),
      ),
    );
  }

  Widget _buildContent(WeatherRepositories provider) {
    final WeatherModel? weather = provider.weather;
    if (weather == null) {
      return Center(
        child:
            Text(LocaleKeys.noDataWeather, style: OneUiText.weatherCondition),
      );
    }
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CurrentWeatherWidget(weather: weather),
          const SizedBox(height: 24),
          HourlyForecastWidget(
            items: weather.visibleHourly,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => HourlyDetailScreen(weather: weather),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DailyForecastWidget(
            items: weather.visibleDaily,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DailyDetailScreen(weather: weather),
              ),
            ),
          ),
          const SizedBox(height: 12),
          MetricGridWidget(current: weather.current),
          const SizedBox(height: 12),
          MetricTrendChartWidget(weather: weather),
          if (provider.compare != null) ...[
            const SizedBox(height: 12),
            CompareYesterdayWidget(compare: provider.compare!),
          ],
        ],
      ),
    );
  }

  Widget _buildError(WeatherRepositories provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_off,
              size: 56,
              color: ColorApp.weatherTextFrost,
            ),
            const SizedBox(height: 12),
            Text(
              provider.error ?? LocaleKeys.commonError,
              textAlign: TextAlign.center,
              style: OneUiText.weatherCondition,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: provider.retry,
              icon: const Icon(Icons.refresh),
              label: Text(LocaleKeys.retry),
            ),
          ],
        ),
      ),
    );
  }
}
