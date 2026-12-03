import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../resources/app_svgs.dart';

class AppSvgIcon extends StatelessWidget {
  final String asset;
  final double size;

  /// null: giữ màu gốc của SVG (vd. logo Google nhiều màu).
  final Color? color;

  const AppSvgIcon(
    this.asset, {
    super.key,
    required this.size,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      package: AppSvgs.package,
      width: size,
      height: size,
      colorFilter:
          color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}
