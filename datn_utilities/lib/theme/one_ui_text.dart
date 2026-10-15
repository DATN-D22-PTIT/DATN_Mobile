import 'package:flutter/material.dart';

import 'color_app.dart';

/// Bộ text style dùng chung cho toàn bộ app.
///
/// Không khai báo [TextStyle] inline trong feature; dùng các style ở đây.
class OneUiText {
  OneUiText._();

  /// Font Inter được khai báo trong package `datn_utilities` nên family đầy đủ
  /// có tiền tố `packages/`.
  static const String fontFamily = 'packages/datn_utilities/Inter';

  // Chung
  static const TextStyle common = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: ColorApp.textDefault,
  );

  static const TextStyle labelTextStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: ColorApp.textGrey,
  );

  static const TextStyle textFieldStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: ColorApp.textDefault,
  );

  static const TextStyle hintTextStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: ColorApp.textGrey,
  );

  static const TextStyle focusTextStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: ColorApp.brand,
  );

  static const TextStyle disableTextStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: ColorApp.textGrey,
  );

  // Màn Dự báo
  static const TextStyle weatherCity = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherTemperature = TextStyle(
    fontFamily: fontFamily,
    fontSize: 110,
    height: 1,
    fontWeight: FontWeight.w300,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherCondition = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextSoft,
  );

  static const TextStyle weatherHighLow = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextFrost,
  );

  static const TextStyle weatherSectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 9.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: ColorApp.weatherTextFrost,
  );

  static const TextStyle weatherHourLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherHourTemperature = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherDayName = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherDayTemperatureLow = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextLow,
  );

  static const TextStyle weatherDayTemperatureHigh = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherMetricLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 9,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextLow,
  );

  static const TextStyle weatherMetricValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ColorApp.weatherTextPrimary,
  );

  // Màn chi tiết dự báo theo giờ
  static const TextStyle weatherDetailTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherDetailSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextFrost,
  );

  static const TextStyle weatherDetailTemperature = TextStyle(
    fontFamily: fontFamily,
    fontSize: 64,
    height: 1.1,
    fontWeight: FontWeight.w300,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherDetailCondition = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextSoft,
  );

  static const TextStyle weatherDetailHighLow = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextLow,
  );

  static const TextStyle weatherChartTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherChartAxisLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 8.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextFrost,
  );

  static const TextStyle weatherHourRowTime = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherPrecipText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextLow,
  );

  // Màn chi tiết dự báo 7 ngày
  static const TextStyle weatherDailyDesc = TextStyle(
    fontFamily: fontFamily,
    fontSize: 9.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextLow,
  );

  static const TextStyle weatherColumnLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 9,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextFrost,
  );

  static const TextStyle weatherHighlightLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: ColorApp.weatherTextLow,
  );

  static const TextStyle weatherHighlightValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: ColorApp.weatherTextPrimary,
  );

  static const TextStyle weatherNavLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: ColorApp.navInactive,
  );

  static const TextStyle weatherNavLabelActive = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: ColorApp.navActive,
  );

  // Màn Bản đồ thời tiết
  // Ô tìm kiếm + chú giải nằm trên nền trắng như các nút nổi.
  static const TextStyle mapSearchHint = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapSearchInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapLegendTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 9.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapLegendTick = TextStyle(
    fontFamily: fontFamily,
    fontSize: 8.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapLayerItem = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapLayerItemActive = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.white,
  );

  static const TextStyle mapCalloutTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapCalloutValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapSheetTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapSheetMeta = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapSheetTemperature = TextStyle(
    fontFamily: fontFamily,
    fontSize: 46,
    height: 1.2,
    fontWeight: FontWeight.w300,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapSheetCondition = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapSheetFeelsLike = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapTileLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapTileValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapSuggestName = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapSuggestSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapNotice = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: ColorApp.white,
  );

  static const TextStyle mapSuggestGroup = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapSovereigntyName = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: ColorApp.mapSovereigntyLabel,
    shadows: [
      Shadow(color: ColorApp.mapSovereigntyHalo, blurRadius: 3),
      Shadow(color: ColorApp.mapSovereigntyHalo, blurRadius: 3),
    ],
  );

  static const TextStyle mapSovereigntyUnit = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.25,
    color: ColorApp.mapSovereigntyLabel,
    shadows: [
      Shadow(color: ColorApp.mapSovereigntyHalo, blurRadius: 3),
      Shadow(color: ColorApp.mapSovereigntyHalo, blurRadius: 3),
    ],
  );

  static const TextStyle mapSovereigntySea = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    fontStyle: FontStyle.italic,
    letterSpacing: 5,
    color: ColorApp.mapSovereigntyLabel,
    shadows: [
      Shadow(color: ColorApp.mapSovereigntyHalo, blurRadius: 3),
      Shadow(color: ColorApp.mapSovereigntyHalo, blurRadius: 3),
    ],
  );
}
