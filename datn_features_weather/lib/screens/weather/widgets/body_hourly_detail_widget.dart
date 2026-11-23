import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import '../model/weather_model.dart';
import 'weather_scene.dart';
import 'hourly_temperature_chart_widget.dart';
import 'detail_header_widget.dart';
import 'item_hourly_detail.dart';
import 'weather_condition_icon.dart';

class BodyHourlyDetailWidget extends StatelessWidget {
  final WeatherModel weather;

  const BodyHourlyDetailWidget({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final List<HourlyItemModel> items = weather.visibleHourly;
    return WeatherScene(
      current: weather.current,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: _buildHeader(context),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: HourlyTemperatureChartWidget(items: items),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) => ItemHourlyDetail(
                item: items[index],
                isFirst: index == 0,
                isLast: index == items.length - 1,
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final HourlyItemModel? current = weather.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DetailHeaderWidget(
          title: LocaleKeys.hourlyDetailTitle,
          subtitle: '${weather.location.name} · ${LocaleKeys.today}',
        ),
        SizedBox(height: 6),
        Row(
          children: [
            Text(
              formatTemp(current?.temperature),
              style: OneUiText.weatherDetailTemperature,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    current?.condition.description ?? '',
                    style: OneUiText.weatherDetailCondition,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Text(
                    formatDetailHighLow(weather.tempMax, weather.tempMin),
                    style: OneUiText.weatherDetailHighLow,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            _WeatherArt(current: current),
          ],
        ),
      ],
    );
  }
}

class _WeatherArt extends StatelessWidget {
  final HourlyItemModel? current;

  const _WeatherArt({required this.current});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return WeatherConditionIcon(
      condition:
          current?.condition ?? ConditionModel(code: '', description: ''),
      isDay: current?.isDay ?? true,
      size: 56,
    );
  }
}
