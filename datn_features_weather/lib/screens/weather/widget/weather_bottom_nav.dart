import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../../weather_map/weather_map_screen.dart';

/// Bottom navigation 5 tab theo Figma; tab "Dự báo" đang active.
class WeatherBottomNav extends StatelessWidget {
  const WeatherBottomNav({super.key});

  static const int _activeIndex = 1;
  static const int _mapIndex = 0;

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
    final bool active = index == _activeIndex;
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
    if (index == _activeIndex) return;
    if (index == _mapIndex) {
      // Bản đồ mở toàn màn hình (không bottom navigation), nút quay lại để về.
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const WeatherMapScreen()),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(LocaleKeys.comingSoon, style: OneUiText.common),
      ),
    );
  }
}

class _NavItem {
  final String label;
  /// Đường dẫn SVG trong [AppSvgs].
  final String icon;

  const _NavItem(this.label, this.icon);
}
