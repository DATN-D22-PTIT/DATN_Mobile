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
