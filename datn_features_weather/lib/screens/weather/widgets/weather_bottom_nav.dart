import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../../account/account_screen.dart';
import '../../data_ai/data_ai_screen.dart';
import '../../news/news_screen.dart';
import '../../weather_map/weather_map_screen.dart';

class WeatherBottomNav extends StatelessWidget {
  final int activeIndex;

  const WeatherBottomNav({super.key, this.activeIndex = forecastIndex});

  static const int mapIndex = 0;
  static const int forecastIndex = 1;
  static const int newsIndex = 2;
  static const int dataIndex = 3;
  static const int accountIndex = 4;

  static List<_NavItem> get _items => [
        _NavItem(LocaleKeys.tabMap, AppSvgs.map),
        _NavItem(LocaleKeys.tabForecast, AppSvgs.cloud),
        _NavItem(LocaleKeys.tabNews, AppSvgs.newspaper),
        _NavItem(LocaleKeys.tabData, AppSvgs.barChart),
        _NavItem(LocaleKeys.tabAccount, AppSvgs.user),
      ];

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      decoration: const BoxDecoration(
        color: ColorApp.white,
        border: Border(top: BorderSide(color: ColorApp.navBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              for (int i = 0; i < _items.length; i++)
                Expanded(child: _buildItem(context, i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    final _NavItem item = _items[index];
    final bool active = index == activeIndex;
    final Color color = active ? ColorApp.navActive : ColorApp.navInactive;
    return InkWell(
      onTap: () => _onTap(context, index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppSvgIcon(item.icon, size: 24, color: color),
          const SizedBox(height: 6),
          Text(
            item.label,
            style: active
                ? OneUiText.weatherNavLabelActive
                : OneUiText.weatherNavLabel,
          ),
        ],
      ),
    );
  }

  void _onTap(BuildContext context, int index) {
    if (index == activeIndex) return;
    final NavigatorState navigator = Navigator.of(context);
    switch (index) {
      case mapIndex:
        navigator
            .push(MaterialPageRoute(builder: (_) => const WeatherMapScreen()));
      case forecastIndex:
        navigator.popUntil((route) => route.isFirst);
      case newsIndex:
        navigator.push(MaterialPageRoute(builder: (_) => const NewsScreen()));
      case accountIndex:
        navigator
            .push(MaterialPageRoute(builder: (_) => const AccountScreen()));
      case dataIndex:
        _openData(context, navigator);
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(LocaleKeys.comingSoon, style: OneUiText.toast),
          ),
        );
    }
  }
}

Future<void> _openData(BuildContext context, NavigatorState navigator) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final List<String> roles = await AccessRoles.current();
  if (!AccessRoles.canResearch(roles)) {
    messenger.showSnackBar(SnackBar(
        content: Text(PersonalPreferences.instance.text(
            'Dữ liệu & AI dành cho Nhà nghiên cứu và Quản trị viên.',
            'Data & AI is available to researchers and administrators.'))));
    return;
  }
  navigator.push(MaterialPageRoute(builder: (_) => const DataAiScreen()));
}

class _NavItem {
  final String label;
  final String icon;

  const _NavItem(this.label, this.icon);
}
