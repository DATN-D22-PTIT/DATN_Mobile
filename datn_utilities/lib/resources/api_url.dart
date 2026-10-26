/// Hằng số URL dùng chung cho toàn bộ app.
///
/// Không hardcode URL trong service; mọi endpoint tham chiếu từ đây.
class UrlDatn {
  UrlDatn._();

  /// Base URL của api-gateway.
  ///
  /// `10.0.2.2` trỏ tới `localhost` của máy chủ khi chạy Android emulator.
  static const String baseUrl = 'http://10.0.2.2:8080/api/v1';

  // Module 2 - địa điểm
  static const String resolveLocation = '/locations/resolve';
  static const String searchLocation = '/locations/search';
  static const String currentLocation = '/locations/current';

  // Module 2 - dự báo
  static const String hourlyForecast = '/forecast/hourly';
  static const String dailyForecast = '/forecast/daily';
  static const String compareForecast = '/forecast/compare-yesterday';

  // Module 1 - bản đồ (service1, public)
  static const String mapConfig = '/map/config';
  static const String mapProvinceBoundaries = '/map/boundaries/provinces';
  static const String mapWeather = '/map/weather';
  static const String mapWeatherAll = '/map/weather/all';

  /// GeoJSON xã/phường/đặc khu của một tỉnh.
  static String mapCommuneBoundaries(String provinceCode) =>
      '/map/boundaries/provinces/$provinceCode/communes';

  // Module 1 - tìm kiếm / tra ngược toạ độ (service1, public)
  static const String geoSuggest = '/geo/search/suggest';
  static const String geoSearch = '/geo/search';
  static const String geoReverse = '/geo/reverse';
  static const String geoMyLocation = '/geo/my-location';

  // Module 6 - tài khoản (authen-service)
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authGoogleToken = '/auth/oauth2/google/token';
  static const String authMe = '/auth/me';
  static const String authRefresh = '/auth/refresh';
  static const String authLogout = '/auth/logout';
  static const String authChangePassword = '/auth/change-password';
  static const String authMyAuditLogs = '/auth/me/audit-logs';

  /// Đổi đường dẫn tương đối của gateway (vd. `/api/v1/map/style.json`) thành
  /// URL tuyệt đối theo host của [baseUrl]; URL tuyệt đối giữ nguyên.
  static String resolve(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return Uri.parse(baseUrl).resolve(path).toString();
  }
}
