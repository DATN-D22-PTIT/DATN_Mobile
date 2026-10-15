import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../resources/app_svgs.dart';

class AppSvgIcon extends StatelessWidget {
  final String asset;
  final double size;
  final Color color;

  const AppSvgIcon(
    this.asset, {
    super.key,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      package: AppSvgs.package,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
