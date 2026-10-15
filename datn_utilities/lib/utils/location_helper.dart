import 'package:geolocator/geolocator.dart';

import '../resources/locale_keys.dart';

/// Lỗi liên quan tới định vị, message đã sẵn sàng để hiển thị.
class LocationException implements Exception {
  final String message;

  const LocationException(this.message);

  @override
  String toString() => message;
}

/// Tiện ích lấy vị trí hiện tại, dùng chung cho các feature cần định vị.
class LocationHelper {
  LocationHelper._();

  /// Vị trí nhanh cho thao tác "vị trí của tôi": dùng vị trí đã biết gần nhất
  /// (tức thì) nếu chưa quá [maxAge], không có thì định vị độ chính xác trung
  /// bình (mạng/Wi-Fi, nhanh hơn GPS chính xác cao nhiều lần).
  static Future<Position> getFastPosition({
    Duration maxAge = const Duration(minutes: 5),
  }) async {
    await _ensurePermission();
    try {
      final Position? last = await Geolocator.getLastKnownPosition();
      if (last != null && DateTime.now().difference(last.timestamp) <= maxAge) {
        return last;
      }
    } catch (_) {
      // Nền tảng không hỗ trợ vị trí đã biết: định vị mới bên dưới.
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (_) {
      throw const LocationException(LocaleKeys.locationFailed);
    }
  }

  static Future<void> _ensurePermission() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(LocaleKeys.locationServiceDisabled);
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationException(LocaleKeys.locationPermissionDenied);
    }
  }

  static Future<Position> getCurrentPosition() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(LocaleKeys.locationServiceDisabled);
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationException(LocaleKeys.locationPermissionDenied);
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      throw const LocationException(LocaleKeys.locationFailed);
    }
  }
}
