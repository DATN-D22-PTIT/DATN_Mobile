import 'dart:ui' as ui;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Thẻ kính mờ trên nền trời (Figma: trắng 16%, viền trắng 26%, background
/// blur 18 ~ sigma 9): làm mờ mây / mặt trời phía sau thẻ.
class WeatherGlassCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double? height;

  const WeatherGlassCard({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding = EdgeInsets.zero,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final BorderRadius shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9),
        child: Container(
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: ColorApp.weatherCardOverlay,
            borderRadius: shape,
            border: Border.all(color: ColorApp.weatherCardBorder),
          ),
          child: child,
        ),
      ),
    );
  }
}
