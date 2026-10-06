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
}
