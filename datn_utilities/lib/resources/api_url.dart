import 'dart:io' show Platform;
class UrlDatn {
  UrlDatn._();

  static final String baseUrl = Platform.isAndroid
      ? 'http://10.0.2.2:8080/api/v1'
      : 'http://localhost:8080/api/v1';

  // Module 2 - địa điểm
  static const String resolveLocation = '/locations/resolve';
  static const String searchLocation = '/locations/search';
  static const String currentLocation = '/locations/current';

  // Module 2 - dự báo
  static const String hourlyForecast = '/forecast/hourly';
  static const String dailyForecast = '/forecast/daily';
  static const String compareForecast = '/forecast/compare-yesterday';

  // Module 1 - bản đồ (service1, public)
  static const String mapAdvisories = '/map/advisories';
  static const String mapConfig = '/map/config';
  static const String mapProvinceBoundaries = '/map/boundaries/provinces';
  static const String mapWeather = '/map/weather';
  static const String mapWeatherAll = '/map/weather/all';
  static const String mapWeatherTimes = '/map/weather/times';

  /// GeoJSON xã/phường/đặc khu của một tỉnh.
  static String mapCommuneBoundaries(String provinceCode) =>
      '/map/boundaries/provinces/$provinceCode/communes';

  // Module 3 - mô phỏng What-if (simulation-service, RESEARCHER / ADMIN)
  static const String simParams = '/simulation/params';
  static const String simAvailability = '/simulation/availability';
  static const String simScenarios = '/simulation/scenarios';
  static String simRunScenario(String id) => '/simulation/scenarios/$id/runs';
  static String simSession(String id) => '/simulation/sessions/$id';
  static String simSessionRegion(String id, String regionCode) =>
      '/simulation/sessions/$id/results/$regionCode';

  // Module 1 - tìm kiếm / tra ngược toạ độ (service1, public)
  static const String geoSuggest = '/geo/search/suggest';
  static const String geoSearch = '/geo/search';
  static const String geoReverse = '/geo/reverse';
  static const String geoMyLocation = '/geo/my-location';

  // Tin thời tiết từ báo điện tử (service1, public): bài mới nhất trước.
  static const String newsWeather = '/news/weather';

  // Module 6 - tài khoản (authen-service)
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authGoogleToken = '/auth/oauth2/google/token';
  static const String authMe = '/auth/me';
  static const String authRefresh = '/auth/refresh';
  static const String authLogout = '/auth/logout';
  static const String authChangePassword = '/auth/change-password';
  static const String authMyAuditLogs = '/auth/me/audit-logs';

  // Module 5 - dữ liệu & AI (nguồn dữ liệu, model AI, xuất Excel)
  static const String dataModels = '/data/models';
  static const String dataExports = '/data/exports';
  static String dataExport(String id) =>
      '/data/exports/${Uri.encodeComponent(id)}';
  static String dataExportDownload(String id) =>
      '/data/exports/${Uri.encodeComponent(id)}/download';

  // Module 4 - trợ lý AI (chatbot-service)
  static const String chatConversations = '/chat/conversations';
  static String chatConversation(String id) =>
      '/chat/conversations/${Uri.encodeComponent(id)}';
  static String chatMessages(String id) => '${chatConversation(id)}/messages';
  static String chatConfirm(String id, String messageId) =>
      '${chatMessages(id)}/${Uri.encodeComponent(messageId)}/confirm';
  static String chatCancel(String id, String messageId) =>
      '${chatMessages(id)}/${Uri.encodeComponent(messageId)}/cancel';

  static String resolve(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return Uri.parse(baseUrl).resolve(path).toString();
  }
}
