import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../component/weather_map_provider.dart';
import 'map_round_button.dart';
import 'weather_map_view_widget.dart';

class BodyWeatherMapWidget extends StatefulWidget {
  const BodyWeatherMapWidget({super.key});

  @override
  State<BodyWeatherMapWidget> createState() => _BodyWeatherMapWidgetState();
}

class _BodyWeatherMapWidgetState extends State<BodyWeatherMapWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WeatherMapProvider>().loadMap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SelectorBase<WeatherMapProvider>(
      selector: (ctx, p) => p.statusMap,
      contextParrent: context,
      onRepositorySuccess: (repo) => const WeatherMapViewWidget(),
      onRepositoryNoData: (repo) => _buildMessage(repo as WeatherMapProvider),
      onRepositoryError: (repo) => _buildMessage(repo as WeatherMapProvider),
      onRepository: (repo) => _buildBackOnly(),
    );
  }

  Widget _buildBackOnly() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 0),
          child: MapRoundButton(
            icon: Icons.chevron_left,
            iconColor: ColorApp.mapBackIcon,
            iconSize: 22,
            glass: true,
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
    );
  }

  Widget _buildMessage(WeatherMapProvider provider) {
    return Stack(
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.map_outlined, size: 56, color: ColorApp.weatherTextFrost),
                const SizedBox(height: 12),
                Text(
                  provider.error?.isNotEmpty == true
                      ? provider.error!
                      : LocaleKeys.mapBoundaryError,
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
        ),
        _buildBackOnly(),
      ],
    );
  }
}
