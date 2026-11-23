import 'package:flutter/widgets.dart';

/// Mã icon và SVG gốc PrimeIcons 7 của frontend web (MIT/PrimeTek).
class MapWebIcons {
  MapWebIcons._();
  static const sun =
      IconData(0xe9c8, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const directions =
      IconData(0xe9a6, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const cloud =
      IconData(0xe945, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const bolt =
      IconData(0xe9db, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const percentage =
      IconData(0xe9be, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const eyeSlash =
      IconData(0xe965, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const asterisk =
      IconData(0xea07, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const sparkles =
      IconData(0xea31, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const wavePulse =
      IconData(0xea0c, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const sync =
      IconData(0xe9e6, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const chartLine =
      IconData(0xe98b, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const warning =
      IconData(0xe922, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const chevronUp =
      IconData(0xe903, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const chevronDown =
      IconData(0xe902, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static const close =
      IconData(0xe90b, fontFamily: 'PrimeIcons', fontPackage: 'datn_utilities');
  static final Map<IconData, String> assets = {
    sun: 'assets/svgs/primeicons/sun.svg',
    directions: 'assets/svgs/primeicons/directions.svg',
    cloud: 'assets/svgs/primeicons/cloud.svg',
    bolt: 'assets/svgs/primeicons/bolt.svg',
    percentage: 'assets/svgs/primeicons/percentage.svg',
    eyeSlash: 'assets/svgs/primeicons/eye-slash.svg',
    asterisk: 'assets/svgs/primeicons/asterisk.svg',
    sparkles: 'assets/svgs/primeicons/sparkles.svg',
    wavePulse: 'assets/svgs/primeicons/wave-pulse.svg',
    sync: 'assets/svgs/primeicons/sync.svg',
    chartLine: 'assets/svgs/primeicons/chart-line.svg',
    warning: 'assets/svgs/primeicons/exclamation-triangle.svg',
    chevronUp: 'assets/svgs/primeicons/chevron-up.svg',
    chevronDown: 'assets/svgs/primeicons/chevron-down.svg',
    close: 'assets/svgs/primeicons/times.svg',
  };

  static const advisoriesByType = {
    'HEAT': sun,
    'HEAT_SEVERE': sun,
    'HEAT_EXTREME': sun,
    'COLD': asterisk,
    'COLD_SEVERE': asterisk,
    'HEAVY_RAIN': cloud,
    'STRONG_WIND': directions,
    'HUMID': percentage,
    'FOG': eyeSlash,
    'THUNDERSTORM': bolt,
    'FROST': sparkles,
    'ROUGH_SEA': wavePulse,
    'STORM': sync,
    'FLOOD': chartLine,
  };
}
