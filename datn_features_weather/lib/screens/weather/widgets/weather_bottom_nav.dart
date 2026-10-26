import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../../account/account_screen.dart';
import '../../weather_map/weather_map_screen.dart';

class WeatherBottomNav extends StatelessWidget {
  final int activeIndex;

  const WeatherBottomNav({super.key, this.activeIndex = forecastIndex});

  static const int mapIndex = 0;
  static const int forecastIndex = 1;
  static const int accountIndex = 4;

  static const List<_NavItem> _items = [
    _NavItem(LocaleKeys.tabMap, AppSvgs.map),
    _NavItem(LocaleKeys.tabForecast, AppSvgs.cloud),
    _NavItem(LocaleKeys.tabSimulation, AppSvgs.sliders),
    _NavItem(LocaleKeys.tabData, AppSvgs.barChart),
    _NavItem(LocaleKeys.tabAccount, AppSvgs.user),
  ];

  @override
  Widget build(BuildContext context) {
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
        navigator.push(MaterialPageRoute(builder: (_) => const WeatherMapScreen()));
      case forecastIndex:
        navigator.popUntil((route) => route.isFirst);
      case accountIndex:
        navigator.push(MaterialPageRoute(builder: (_) => const AccountScreen()));
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(LocaleKeys.comingSoon, style: OneUiText.toast),
          ),
        );
    }
  }
}

class _NavItem {
  final String label;
  final String icon;

  const _NavItem(this.label, this.icon);
}
