import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../component/weather_provider.dart';
import '../model/weather_model.dart';
import 'current_weather_widget.dart';
import 'daily_forecast_widget.dart';
import 'hourly_forecast_widget.dart';
import 'metric_grid_widget.dart';

/// Body màn Dự báo: nền gradient + nội dung theo trạng thái provider.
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
      context.read<WeatherProvider>().loadForecast();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ColorApp.weatherGradientTop,
              ColorApp.weatherGradientMid,
              ColorApp.weatherGradientBottom,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            _buildDecorations(),
            SafeArea(
              bottom: false,
              child: SelectorBase<WeatherProvider>(
                selector: (ctx, p) => p.statusWeather,
                contextParrent: context,
                onRepositorySuccess: (repo) =>
                    _buildContent(repo as WeatherProvider),
                onRepositoryNoData: (repo) => const Center(
                  child: EmptyListIndicator(title: LocaleKeys.noDataWeather),
                ),
                onRepositoryError: (repo) =>
                    _buildError(repo as WeatherProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecorations() {
    return const IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -80,
            child: _Glow(size: 280, color: ColorApp.weatherGlowStrong),
          ),
          Positioned(
            top: 560,
            left: -70,
            child: _Glow(size: 200, color: ColorApp.weatherGlow),
          ),
          Positioned(
            top: 540,
            right: -65,
            child: _Glow(size: 150, color: ColorApp.weatherGlowSoft),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(WeatherProvider provider) {
    final WeatherModel? weather = provider.weather;
    if (weather == null) {
      return const Center(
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
          HourlyForecastWidget(items: weather.visibleHourly),
          const SizedBox(height: 12),
          DailyForecastWidget(items: weather.visibleDaily),
          const SizedBox(height: 12),
          MetricGridWidget(current: weather.current),
        ],
      ),
    );
  }

  Widget _buildError(WeatherProvider provider) {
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
              label: const Text(LocaleKeys.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
