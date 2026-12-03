import 'package:flutter/material.dart';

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

  // Nhiều mây (ban ngày cùng họ xanh với Figma Dự báo, đậm dần theo thời tiết xấu)
  static const Color weatherCloudyDayTop = Color(0xFF2B67B0);
  static const Color weatherCloudyDayMid = Color(0xFF6A9ED3);
  static const Color weatherCloudyDayBottom = Color(0xFFC4DDF1);
  static const Color weatherCloudyNightTop = Color(0xFF0E1826);
  static const Color weatherCloudyNightMid = Color(0xFF1E2E42);
  static const Color weatherCloudyNightBottom = Color(0xFF354A64);

  // Mưa
  static const Color weatherRainDayTop = Color(0xFF2A4F80);
  static const Color weatherRainDayMid = Color(0xFF4F7AAD);
  static const Color weatherRainDayBottom = Color(0xFF9BBADA);
  static const Color weatherRainNightTop = Color(0xFF080E17);
  static const Color weatherRainNightMid = Color(0xFF142230);
  static const Color weatherRainNightBottom = Color(0xFF24394E);

  // Mưa dông
  static const Color weatherThunderDayTop = Color(0xFF1B2D4F);
  static const Color weatherThunderDayMid = Color(0xFF34507A);
  static const Color weatherThunderDayBottom = Color(0xFF6884A8);
  static const Color weatherThunderNightTop = Color(0xFF05070D);
  static const Color weatherThunderNightMid = Color(0xFF0F1522);
  static const Color weatherThunderNightBottom = Color(0xFF1E2836);

  // Sương mù
  static const Color weatherFogDayTop = Color(0xFF6E8DB0);
  static const Color weatherFogDayMid = Color(0xFFA3BCD5);
  static const Color weatherFogDayBottom = Color(0xFFDCE7F1);
  static const Color weatherFogNightTop = Color(0xFF161C22);
  static const Color weatherFogNightMid = Color(0xFF26313B);
  static const Color weatherFogNightBottom = Color(0xFF3D4A55);

  // Tuyết
  static const Color weatherSnowDayTop = Color(0xFF5C88BD);
  static const Color weatherSnowDayMid = Color(0xFF9BBBDF);
  static const Color weatherSnowDayBottom = Color(0xFFE3EEF8);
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
  static const Color weatherTrendUp = Color(0xFFFCD34D);
  static const Color weatherTrendDown = Color(0xFF86EFAC);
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
  static const Color mapTimelineTrack = Color(0xFFDCE7EF);
  static const Color mapTimelineTick = Color(0xFFA9BBCB);
  static const Color mapTimelinePill = Color(0xFFE7F7F7);
  static const Color mapTimelineCompactBg = Color(0xFFF7FAFC);

  // Mô phỏng What-if trên bản đồ
  static const Color mapSimEditedBg = Color(0xFFE7F7F7);
  static const Color mapSimWarnBg = Color(0xFFFFF7ED);
  static const Color mapSimWarnBorder = Color(0xFFFED7AA);
  static const Color mapSimWarn = Color(0xFFC2410C);
  static const Color mapSimErrorBg = Color(0xFFFEF2F2);
  static const Color mapSimError = Color(0xFFDC2626);
  static const Color mapSimRunningBg = Color(0xFFF0FBFB);
  static const Color mapSimDisabled = Color(0xFFB6C6D3);

  // Mô phỏng What-if trên bản đồ

  // Toast (SnackBar) toàn app: nền xanh ngọc đậm, chữ trắng.
  static const Color toastBackground = Color(0xFF0F766E);

  // Màn Tài khoản
  static const Color accountBackground = Color(0xFFF7FAFC);
  static const Color accountTextPrimary = Color(0xFF011D35);
  static const Color accountTextStrong = Color(0xFF102A43);
  static const Color accountTextMuted = Color(0xFF627D98);
  static const Color accountBorder = Color(0xFFDCE7EF);
  static const Color accountCardTop = Color(0xFF0B8F8E);
  static const Color accountCardBottom = Color(0xFF14B8B5);
  static const Color accountCardEmail = Color(0xFFD6FBFA);
  static const Color accountCardDecor = Color(0x0FFFFFFF);
  static const Color accountAvatarBg = Color(0x40FFFFFF);
  static const Color accountPillBg = Color(0x38FFFFFF);
  static const Color accountAccent = Color(0xFF0EA5A4);
  static const Color accountIconTealBg = Color(0xFFEEF4FF);
  static const Color accountIconAmber = Color(0xFFF59E0B);
  static const Color accountIconAmberBg = Color(0xFFFEF3C7);
  static const Color accountIconBlue = Color(0xFF3B82F6);
  static const Color accountIconRed = Color(0xFFEF4444);
  static const Color accountIconRedBg = Color(0xFFFEE2E2);
  static const Color accountScrim = Color(0x73031019);
  static const Color accountPopupShadow = Color(0x2E061A2A);
  static const Color accountPopupIconBg = Color(0xFFE7F7F7);
  static const Color accountButtonShadow = Color(0x400EA5A4);
  static const Color accountCloseBg = Color(0xFFF1F5F9);
  static const Color accountCloseIcon = Color(0xFF475569);
  static const Color accountHint = Color(0xFF94A3B8);
  static const Color accountFieldDisabledBg = Color(0xFFEEF4FF);
  static const Color accountDivider = Color(0xFFEEF2F6);
  static const Color accountSuccess = Color(0xFF0E9F6E);
  static const Color accountSuccessBg = Color(0xFFDEF7EC);
  static const Color accountError = Color(0xFFDC2626);
  static const Color accountInfoText = Color(0xFF0B6E6D);
  static const Color accountButtonDisabled = Color(0xFFB7E4E3);
  static const Color accountTableHeadBg = Color(0xFFF7FAFC);

  // Màn Đăng nhập / Đăng ký
  static const Color authBgTop = Color(0xFF0A6B6A);
  static const Color authBgMid = Color(0xFF12A9A4);
  static const Color authBgBottom = Color(0xFF63C7E2);
  static const Color authDecorStrong = Color(0x14FFFFFF);
  static const Color authDecorSoft = Color(0x0DFFFFFF);
  static const Color authGlass = Color(0x33FFFFFF);
  static const Color authSubtitle = Color(0xFFD6FBFA);
  static const Color authLabel = Color(0xFF627D98);
  static const Color authFieldBg = Color(0xFFF7FAFC);
  static const Color authBorder = Color(0xFFDCE7EF);
  static const Color authHint = Color(0xFF94A3B8);
  static const Color authText = Color(0xFF102A43);
  static const Color authAccent = Color(0xFF0EA5A4);
  static const Color authButtonShadow = Color(0x470EA5A4);
  static const Color authError = Color(0xFFEF4444);
  // Cảnh báo bản đồ: palette của frame Figma mobile.
  static const Color mapAlertDanger = Color(0xFFEF2028);
  static const Color mapAlertDangerBg = Color(0xFFFEE2E2);
  static const Color mapAlertWarning = Color(0xFFC74C00);
  static const Color mapAlertWarningBg = Color(0xFFFFEDD5);
  static const Color mapAlertInfo = Color(0xFF0284C7);
  static const Color mapAlertInfoBg = Color(0xFFE0F2FE);
  static const Color mapAlertSegmentBg = Color(0xFFEEF4FF);
  static const Color mapAlertHandle = Color(0xFFD9E6ED);
  static const Color mapAlertSwitchOff = Color(0xFFCBD5E1);
  static const Color skyDayTop = Color(0xFF2878B4);
  static const Color skyDayA = Color(0xFF559ACF);
  static const Color skyDayB = Color(0xFFA0C9E5);
  static const Color skyDayBottom = Color(0xFFDCE8ED);
  static const Color skyCloudyTop = Color(0xFF658BA8);
  static const Color skyCloudyMid = Color(0xFFA6BDCC);
  static const Color skyCloudyBottom = Color(0xFFDCE3E6);
  static const Color skySunriseTop = Color(0xFF7197B7);
  static const Color skySunriseMid = Color(0xFFB7B9CB);
  static const Color skySunriseBottom = Color(0xFFF6CCB0);
  static const Color skySunriseGlowA = Color(0xFFFFC887);
  static const Color skySunriseGlowB = Color(0xFFEDBDAB);
  static const Color skySunsetTop = Color(0xFF395773);
  static const Color skySunsetMid = Color(0xFF8C819E);
  static const Color skySunsetBottom = Color(0xFFE6A07A);
  static const Color skySunsetGlowA = Color(0xFFFFC36B);
  static const Color skySunsetGlowB = Color(0xFFD58C79);
  static const Color skyLightRainTop = Color(0xFF6C879C);
  static const Color skyLightRainMid = Color(0xFF9EAFBC);
  static const Color skyLightRainBottom = Color(0xFFCCD5DC);
  static const Color skyHeavyRainTop = Color(0xFF344C60);
  static const Color skyHeavyRainMid = Color(0xFF627B8E);
  static const Color skyHeavyRainBottom = Color(0xFFA0B1BF);
  static const Color skyStormTop = Color(0xFF152B3C);
  static const Color skyStormMid = Color(0xFF354F62);
  static const Color skyStormBottom = Color(0xFF718593);
  static const Color skyFogTop = Color(0xFF849EAF);
  static const Color skyFogMid = Color(0xFFBBC9D2);
  static const Color skyFogBottom = Color(0xFFDBE2E6);
  static const Color skyNightTop = Color(0xFF0C1C36);
  static const Color skyNightMid = Color(0xFF263E60);
  static const Color skyNightBottom = Color(0xFF60738A);
  static const Color skySunLight = Color(0xFFFFF8EA);
  static const Color skySunOrb = Color(0xFFFFFDF3);
  static const Color skyHorizonOrb = Color(0xFFFFF2CC);
  static const Color skyHorizonGlow = Color(0xFFFFDB9C);
  static const Color skyHorizonGlow2 = Color(0xFFFFC67A);
  static const Color skyMoonOrb = Color(0xFFE2EAFA);
  static const Color skyMoonGlow = Color(0xFFDBEAFE);
  static const Color skyHaze = Color(0xFFE9F0F3);
  static const Color skyHazeNight = Color(0xFF172B46);
  static const Color skyHazeWarm = Color(0xFFFFD08A);
  static const Color skyLightning = Color(0xFFE1E8FF);
  static const Color skyLightningSoft = Color(0xFFC5D4F5);
  static const Color skyLightningStrong = Color(0xFFEDF0FF);
  static const Color skyRain = Color(0xFFD7E6F2);
  static const Color skyScrim = Color(0xFF0F2A3D);

  // Tin thời tiết (Figma "❖ Tin tức"): nền / chữ / viền dùng chung bảng màu tài khoản.
  static const Color newsSourceBg = Color(0x1F0EA5A4);
  static const Color newsNoteBg = Color(0xFFEEF4FF);
  static const Color newsSkeleton = Color(0xFFE6EDF2);
  static const Color newsThumbTop = Color(0xFF8CBDEB);
  static const Color newsThumbBottom = Color(0xFF4A73A8);
  static const Color newsErrorBg = Color(0x1FEF4444);
  static const Color newsMutedBg = Color(0x1F627D98);
  static const Color newsToolbarDisabled = Color(0xFFC3D1DC);
}
