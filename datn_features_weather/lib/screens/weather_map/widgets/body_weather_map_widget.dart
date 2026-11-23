import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/weather_map_repositories.dart';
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
      context.read<WeatherMapRepositories>().loadMap();
    });
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SelectorBase<WeatherMapRepositories>(
      selector: (ctx, p) => p.statusMap,
      contextParrent: context,
      onRepositorySuccess: (repo) => WeatherMapViewWidget(),
      onRepositoryNoData: (repo) =>
          _buildMessage(repo as WeatherMapRepositories),
      onRepositoryError: (repo) =>
          _buildMessage(repo as WeatherMapRepositories),
      onRepository: (repo) => _buildBackOnly(),
    );
  }

  Widget _buildBackOnly() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 11, 16, 0),
          child: MapRoundButton(
            icon: Icons.chevron_left,
            iconColor: ColorApp.mapTextPrimary,
            iconSize: 22,
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
    );
  }

  Widget _buildMessage(WeatherMapRepositories provider) {
    return Stack(
      children: [
        Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.map_outlined,
                    size: 56, color: ColorApp.weatherTextFrost),
                SizedBox(height: 12),
                Text(
                  provider.error?.isNotEmpty == true
                      ? provider.error!
                      : LocaleKeys.mapBoundaryError,
                  textAlign: TextAlign.center,
                  style: OneUiText.weatherCondition,
                ),
                SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: provider.retry,
                  icon: Icon(Icons.refresh),
                  label: Text(LocaleKeys.retry),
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
