import 'package:flutter/material.dart';

/// Bảng màu dùng chung cho toàn bộ app.
///
/// Mọi màu hiển thị phải tham chiếu từ đây, không hardcode hex trong feature.
class ColorApp {
  ColorApp._();

  // Brand
  static const Color brand = Color(0xFF006885);
  static const Color brand2 = Color(0xFFDBA410);
  static const Color colorDBA410 = Color(0xFFDBA410);

  // Text
  static const Color textDefault = Color(0xFF00313E);
  static const Color textGrey = Color(0xFF928E85);

  // Background
  static const Color backgroundDefault = Color(0xFFF8FCFF);
  static const Color white = Color(0xFFFFFFFF);

  // Line
  static const Color line = Color(0xFFC9D4E4);

  // Status
  static const Color statusSuccess = Color(0xFF0CBA71);
  static const Color statusWarning = Color(0xFFDE842F);
  static const Color statusFail = Color(0xFFFF0000);

  // Weather forecast gradient (Figma "Dự báo")
  static const Color weatherGradientTop = Color(0xFF0A6B6A);
  static const Color weatherGradientMid = Color(0xFF12A9A4);
  static const Color weatherGradientBottom = Color(0xFF63C7E2);

  // Weather surfaces / text on gradient
  static const Color weatherCardOverlay = Color(0x29FFFFFF); // white 16%
  static const Color weatherDivider = Color(0x29FFFFFF); // white 16%
  static const Color weatherRangeTrack = Color(0x3DFFFFFF); // white 24%
  static const Color weatherTextPrimary = Color(0xFFFFFFFF);
  static const Color weatherTextFrost = Color(0xFFD6FBFA);
  static const Color weatherTextSoft = Color(0xFFE8FEFD);
  static const Color weatherTextLow = Color(0xFFCFEFFB);

  // Weather range bar gradient
  static const Color weatherRangeStart = Color(0xFF7DD3FC);
  static const Color weatherRangeEnd = Color(0xFFFBD38D);

  // Weather background glow (decorative ellipses)
  static const Color weatherGlowStrong = Color(0x14FFFFFF); // white 8%
  static const Color weatherGlow = Color(0x0FFFFFFF); // white 6%
  static const Color weatherGlowSoft = Color(0x0DFFFFFF); // white 5%

  // Bottom navigation
  static const Color navInactive = Color(0xFF627D98);
  static const Color navActive = Color(0xFF0EA5A4);
  static const Color navBorder = Color(0xFFDCE7EF);
}
