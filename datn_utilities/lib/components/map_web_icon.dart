import 'package:flutter/material.dart';
import '../resources/map_web_icons.dart';
import 'app_svg_icon.dart';

/// Render đường path SVG gốc của web, không dùng font để vẽ PrimeIcons.
class MapWebIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;
  const MapWebIcon(this.icon, {super.key, this.size = 20, this.color});
  @override
  Widget build(BuildContext context) {
    final asset = MapWebIcons.assets[icon];
    if (asset == null) return Icon(icon, size: size, color: color);
    return Center(
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox(
            width: size,
            height: size,
            child: AppSvgIcon(asset,
                size: size, color: color ?? IconTheme.of(context).color)));
  }
}
