import 'package:flutter/material.dart';

import 'color_app.dart';

class OneUiText {
  OneUiText._();

  static const String fontFamily = 'packages/datn_utilities/Inter';

  // Chung
  static const TextStyle toast = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: ColorApp.white,
  );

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

  // Thanh thời gian 12 giờ (bản đồ)
  static const TextStyle mapTimelineTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapTimelineSub = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapTimelinePill = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: ColorApp.mapAccent,
  );

  static const TextStyle mapTimelineTick = TextStyle(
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

  // Mô phỏng What-if trên bản đồ
  static const TextStyle mapButtonPrimary = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ColorApp.white,
  );

  static const TextStyle mapButtonSecondary = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapSimHint = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapAccent,
  );

  static const TextStyle mapSimBadge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 9,
    fontWeight: FontWeight.w700,
    color: ColorApp.white,
  );

  static const TextStyle mapSimBase = TextStyle(
    fontFamily: fontFamily,
    fontSize: 9,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapSimValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapSimUnit = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapSimError = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapSimError,
  );

  static const TextStyle mapSimDelta = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapAccent,
  );

  static const TextStyle mapSimQuick = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapSimStatusTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: ColorApp.mapTextPrimary,
  );

  static const TextStyle mapSimStatusText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapTextMuted,
  );

  static const TextStyle mapSimWarnText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.mapSimWarn,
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

  // Màn Tài khoản
  static const TextStyle accountTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: ColorApp.accountTextPrimary,
  );

  static const TextStyle accountInitials = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: ColorApp.white,
  );

  static const TextStyle accountName = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: ColorApp.white,
  );

  static const TextStyle accountEmail = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountCardEmail,
  );

  static const TextStyle accountRolePill = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.white,
  );

  static const TextStyle accountStatLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountStatValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextPrimary,
  );

  static const TextStyle accountMenuTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountMenuSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountPopupTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountPopupDesc = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    height: 1.44,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountPopupButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.white,
  );

  static const TextStyle accountPopupLater = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  // Màn con Tài khoản (Thông tin cá nhân, Đổi mật khẩu, Lịch sử hoạt động)
  static const TextStyle accountSubTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: ColorApp.accountTextPrimary,
  );

  static const TextStyle accountSubCaption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountSectionLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountFieldLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountFieldText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountFieldHint = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountHint,
  );

  static const TextStyle accountFieldDisabled = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountHelper = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountFieldError = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountError,
  );

  static const TextStyle accountButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ColorApp.white,
  );

  static const TextStyle accountTextButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountRuleOk = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountRuleTodo = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountNote = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    height: 1.45,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountInfo = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: ColorApp.accountInfoText,
  );

  static const TextStyle accountFormError = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: ColorApp.accountError,
  );

  static const TextStyle accountSummaryName = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountSummaryMeta = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountSummaryInitials = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: ColorApp.white,
  );

  static const TextStyle accountPillAccent = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountAccent,
  );

  static const TextStyle accountPillSuccess = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountSuccess,
  );

  static const TextStyle accountPillError = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountError,
  );

  static const TextStyle accountRoleChip = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountChip = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountChipActive = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountAccent,
  );

  static const TextStyle accountGroupLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountItemTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountItemSub = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountItemTime = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountEmpty = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountSheetTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountOptionText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountOptionSelected = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountAccent,
  );

  static const TextStyle accountFactLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountFactValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountDiffHead = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle accountDiffField = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle accountDiffBefore = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountHint,
  );

  static const TextStyle accountDiffAfter = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountSuccess,
  );

  static const TextStyle accountCloseButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  // Màn Đăng nhập / Đăng ký
  static const TextStyle authBrand = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: ColorApp.white,
  );

  static const TextStyle authBrandSub = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: ColorApp.authSubtitle,
  );

  static const TextStyle authTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: ColorApp.white,
  );

  static const TextStyle authSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: ColorApp.authSubtitle,
  );

  static const TextStyle authRegisterTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: ColorApp.white,
  );

  static const TextStyle authRegisterSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: ColorApp.authSubtitle,
  );

  static const TextStyle authLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.authLabel,
  );

  static const TextStyle authInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: ColorApp.authText,
  );

  static const TextStyle authHint = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: ColorApp.authHint,
  );

  static const TextStyle authInputCompact = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: ColorApp.authText,
  );

  static const TextStyle authHintCompact = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: ColorApp.authHint,
  );

  static const TextStyle authCheckLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.authText,
  );

  static const TextStyle authLink = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.authAccent,
  );

  static const TextStyle authLinkBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    color: ColorApp.authAccent,
  );

  static const TextStyle authMuted = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.authLabel,
  );

  static const TextStyle authButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ColorApp.white,
  );

  static const TextStyle authDivider = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.authLabel,
  );

  static const TextStyle authGoogle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.authText,
  );

  static const TextStyle authTerms = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: ColorApp.authHint,
  );

  static const TextStyle authSecurity = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.authHint,
  );

  static const TextStyle authFieldError = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.authError,
  );

  static const TextStyle authFormError = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: ColorApp.authError,
  );

  // Màn Khởi động
  static const TextStyle splashMessage = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: ColorApp.authSubtitle,
  );
  static const TextStyle mapAlertHeading = TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: ColorApp.mapTextPrimary);
  static const TextStyle mapAlertRegion = TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: ColorApp.mapTextPrimary);
  static const TextStyle mapAlertSubtitle = TextStyle(
      fontFamily: fontFamily,
      fontSize: 11,
      fontWeight: FontWeight.w400,
      color: ColorApp.mapTextMuted,
      height: 1.35);
  static const TextStyle mapAlertFilter = TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: ColorApp.mapTextMuted);
  static const TextStyle mapAlertMeta = TextStyle(
      fontFamily: fontFamily,
      fontSize: 10,
      fontWeight: FontWeight.w400,
      color: ColorApp.mapTextMuted,
      height: 1.4);
  static const TextStyle mapAlertBadge = TextStyle(
      fontFamily: fontFamily,
      fontSize: 10,
      fontWeight: FontWeight.w700,
      color: ColorApp.white);

  // Trợ lý AI
  static const TextStyle chatBubble = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13.5,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextPrimary,
  );

  static const TextStyle chatBubbleUser = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13.5,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: ColorApp.white,
  );

  static const TextStyle chatInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextPrimary,
  );

  static const TextStyle chatChip = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountAccent,
  );

  // Tin thời tiết
  static const TextStyle newsTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle newsSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle newsNote = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle newsDay = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle newsDayCount = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle newsCardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.36,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle newsCardSummary = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle newsSource = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountAccent,
  );

  static const TextStyle newsTime = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle newsRead = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountAccent,
  );

  static const TextStyle newsStateTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle newsStateMessage = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.42,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle newsRetry = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: ColorApp.accountAccent,
  );

  static const TextStyle newsReaderTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle newsReaderDomain = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle newsSheetTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.38,
    color: ColorApp.accountTextStrong,
  );

  static const TextStyle newsSheetUrl = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextMuted,
  );

  static const TextStyle newsSheetAction = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: ColorApp.accountTextStrong,
  );
}
