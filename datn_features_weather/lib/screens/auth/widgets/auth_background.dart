import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;

  final double decorLeft;

  final bool showSideDecor;

  const AuthBackground({
    super.key,
    required this.child,
    this.decorLeft = 250,
    this.showSideDecor = true,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            ColorApp.authBgTop,
            ColorApp.authBgMid,
            ColorApp.authBgBottom
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: decorLeft,
            top: -90,
            child: const _Circle(size: 260, color: ColorApp.authDecorStrong),
          ),
          if (showSideDecor)
            const Positioned(
              left: -80,
              top: 110,
              child: _Circle(size: 200, color: ColorApp.authDecorSoft),
            ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final Color color;

  const _Circle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
