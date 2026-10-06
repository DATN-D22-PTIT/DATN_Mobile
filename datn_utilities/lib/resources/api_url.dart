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
}
