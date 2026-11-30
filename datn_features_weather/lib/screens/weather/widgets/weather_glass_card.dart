import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Thẻ kính mờ trên nền trời (Figma: trắng 16%, viền trắng 26%, background
/// nền mờ nhẹ, không blur để giữ hiệu năng).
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
    // Không dùng BackdropFilter: nền trời chuyển động nên mỗi thẻ sẽ phải làm
    // mờ lại phần nền phía sau ở từng khung hình, rất nặng GPU.
    return Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: ColorApp.weatherCardOverlay,
        borderRadius: shape,
        border: Border.all(color: ColorApp.weatherCardBorder),
      ),
      child: child,
    );
  }
}
