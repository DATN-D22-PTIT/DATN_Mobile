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

  // Trời quang - Bình minh
  static const Color weatherDawnTop = Color(0xFF2C3E73);
  static const Color weatherDawnMid = Color(0xFFB76A86);
  static const Color weatherDawnBottom = Color(0xFFF6AE6B);

  // Trời quang - Ban ngày
  static const Color weatherGradientTop = Color(0xFF0F5BC0);
  static const Color weatherGradientMid = Color(0xFF3F97E2);
  static const Color weatherGradientBottom = Color(0xFFB7DEF7);

  // Trời quang - Hoàng hôn
  static const Color weatherDuskTop = Color(0xFF2E2A66);
  static const Color weatherDuskMid = Color(0xFFB74E80);
  static const Color weatherDuskBottom = Color(0xFFF29A5B);

  // Trời quang - Ban đêm
  static const Color weatherNightTop = Color(0xFF050A1F);
  static const Color weatherNightMid = Color(0xFF0B1C3A);
  static const Color weatherNightBottom = Color(0xFF1E3560);

  // Nhiều mây
  static const Color weatherCloudyDayTop = Color(0xFF5C7899);
  static const Color weatherCloudyDayMid = Color(0xFF8AA6C0);
  static const Color weatherCloudyDayBottom = Color(0xFFC2D4E3);
  static const Color weatherCloudyNightTop = Color(0xFF0E1826);
  static const Color weatherCloudyNightMid = Color(0xFF1E2E42);
  static const Color weatherCloudyNightBottom = Color(0xFF354A64);

  // Mưa
  static const Color weatherRainDayTop = Color(0xFF47596E);
  static const Color weatherRainDayMid = Color(0xFF637D95);
  static const Color weatherRainDayBottom = Color(0xFF93A8BC);
  static const Color weatherRainNightTop = Color(0xFF080E17);
  static const Color weatherRainNightMid = Color(0xFF142230);
  static const Color weatherRainNightBottom = Color(0xFF24394E);

  // Mưa dông
  static const Color weatherThunderDayTop = Color(0xFF2A3040);
  static const Color weatherThunderDayMid = Color(0xFF3E4860);
  static const Color weatherThunderDayBottom = Color(0xFF5C6A85);
  static const Color weatherThunderNightTop = Color(0xFF05070D);
  static const Color weatherThunderNightMid = Color(0xFF0F1522);
  static const Color weatherThunderNightBottom = Color(0xFF1E2836);

  // Sương mù
  static const Color weatherFogDayTop = Color(0xFF93A1AE);
  static const Color weatherFogDayMid = Color(0xFFB7C1CB);
  static const Color weatherFogDayBottom = Color(0xFFDAE0E5);
  static const Color weatherFogNightTop = Color(0xFF161C22);
  static const Color weatherFogNightMid = Color(0xFF26313B);
  static const Color weatherFogNightBottom = Color(0xFF3D4A55);

  // Tuyết
  static const Color weatherSnowDayTop = Color(0xFF8397AD);
  static const Color weatherSnowDayMid = Color(0xFFB0C0D0);
  static const Color weatherSnowDayBottom = Color(0xFFE1E9F0);
  static const Color weatherSnowNightTop = Color(0xFF101A2B);
  static const Color weatherSnowNightMid = Color(0xFF1F2E45);
  static const Color weatherSnowNightBottom = Color(0xFF354E6B);

  // Màu hiệu ứng (mặt trời, sao/trăng, mây)
  static const Color weatherSun = Color(0xFFFFE0A3);
  static const Color weatherSunCore = Color(0xFFFFF4D6);
  static const Color weatherStar = Color(0xFFFFFFFF);
  static const Color weatherCloud = Color(0xFFFFFFFF);
  static const Color weatherCloudNight = Color(0xFFAFC2D6);
  static const Color weatherMoon = Color(0xFFF3F6FA);
  static const Color weatherVignette = Color(0xFF000000);

  static const Color weatherCardOverlay = Color(0x29FFFFFF);
  static const Color weatherCardBorder = Color(0x42FFFFFF);
  static const Color weatherDivider = Color(0x29FFFFFF);
  static const Color weatherRangeTrack = Color(0x3DFFFFFF);
  static const Color weatherIconButton = Color(0x2EFFFFFF);

  static const Color weatherChartAreaTop = Color(0x61FFFFFF);
  static const Color weatherChartAreaBottom = Color(0x05FFFFFF);
  static const Color weatherTextPrimary = Color(0xFFFFFFFF);
  // Theo Figma "Dự báo": tiêu đề mục / cao-thấp #D6FBFA, mô tả + icon chỉ số
  // #E8FEFD, nhiệt độ thấp / nhãn chỉ số #CFEFFB.
  static const Color weatherTextFrost = Color(0xFFD6FBFA);
  static const Color weatherTextSoft = Color(0xFFE8FEFD);
  static const Color weatherTextLow = Color(0xFFCFEFFB);

  /// Icon mặt trời / mặt trăng (Figma #FDE68A); mây, mưa dùng trắng.
  static const Color weatherSunIcon = Color(0xFFFDE68A);

  static const Color weatherRangeStart = Color(0xFF7DD3FC);
  static const Color weatherRangeEnd = Color(0xFFFBD38D);

  static const Color weatherGlowStrong = Color(0x14FFFFFF);
  static const Color weatherGlow = Color(0x0FFFFFFF);
  static const Color weatherGlowSoft = Color(0x0DFFFFFF);

  static const Color navInactive = Color(0xFF627D98);
  static const Color navActive = Color(0xFF0EA5A4);
  static const Color navBorder = Color(0xFFDCE7EF);

  // Màn Bản đồ thời tiết
  static const Color mapFallbackBackground = Color(0xFF0E3A4A);
  static const Color mapGlass = Color(0x1FFFFFFF);
  static const Color mapGlassBorder = Color(0xFFFFFFFF);
  static const Color mapGlassHint = Color(0xD9FFFFFF);
  static const Color mapBackIcon = Color(0xFFF0F0F0);
  static const Color mapButton = Color(0xF2FFFFFF);
  static const Color mapAccent = Color(0xFF0EA5A4);
  static const Color mapTextPrimary = Color(0xFF011D35);
  static const Color mapTextMuted = Color(0xFF627D98);
  static const Color mapDivider = Color(0xFFDCE7EF);
  static const Color mapTile = Color(0xFFEEF4FF);
  static const Color mapIconBlue = Color(0xFF3B82F6);
  static const Color mapIconAmber = Color(0xFFF59E0B);
  static const Color mapNoData = Color(0xFF9CA3AF);
  static const Color mapProvinceLine = Color(0xFFFFFFFF);
  static const Color mapProvinceSelected = Color(0xFF011D35);
  static const Color mapShadow = Color(0x290A1C33);
  static const Color mapTextShadow = Color(0x66000000);
  static const Color mapSovereigntyLabel = Color(0xFF0B3C5D);
  static const Color mapSovereigntyHalo = Color(0xE6FFFFFF);
}
