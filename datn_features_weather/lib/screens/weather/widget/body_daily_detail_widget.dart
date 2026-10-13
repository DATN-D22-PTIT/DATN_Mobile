import 'dart:math' as math;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';
import '../model/weather_model.dart';
import '../theme/weather_scene.dart';
import '../util/weather_util.dart';
import 'detail_header_widget.dart';
import 'highlight_indices_widget.dart';
import 'item_daily_detail.dart';

class BodyDailyDetailWidget extends StatelessWidget {
  final WeatherModel weather;

  const BodyDailyDetailWidget({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    final List<DailyItemModel> items = weather.visibleDaily;
    final List<double> lows =
        items.map((e) => e.tempMin).whereType<double>().toList();
    final List<double> highs =
        items.map((e) => e.tempMax).whereType<double>().toList();
    final double globalMin = lows.isEmpty ? 0 : lows.reduce(math.min);
    final double globalMax = highs.isEmpty ? 1 : highs.reduce(math.max);

    final DateTime updated = weather.current?.time ?? DateTime.now();

    return WeatherScene(
      current: weather.current,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: DetailHeaderWidget(
                  title: LocaleKeys.dailyDetailTitle,
                  subtitle: '${weather.location.name} · '
                      '${LocaleKeys.updatedAt} '
                      '${formatUpdatedAt(updated)}',
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverToBoxAdapter(child: _buildListHeader()),
            SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) => ItemDailyDetail(
                item: items[index],
                index: index,
                isLast: index == items.length - 1,
                globalMin: globalMin,
                globalMax: globalMax,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HighlightIndicesWidget(current: weather.current),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildListHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: const BoxDecoration(
        color: ColorApp.weatherCardOverlay,
        border: Border(
          top: BorderSide(color: ColorApp.weatherCardBorder),
          left: BorderSide(color: ColorApp.weatherCardBorder),
          right: BorderSide(color: ColorApp.weatherCardBorder),
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: const Row(
        children: [
          Text(LocaleKeys.dailyColumnDay,
              style: OneUiText.weatherColumnLabel),
          Spacer(),
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Text(LocaleKeys.dailyColumnTemp,
                style: OneUiText.weatherColumnLabel),
          ),
        ],
      ),
    );
  }
}
