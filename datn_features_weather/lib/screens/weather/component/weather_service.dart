import 'package:datn_utilities/index.dart';

import '../model/forecast_model.dart';
import '../model/location_model.dart';

/// Service gọi Module 2 (địa điểm + dự báo) qua api-gateway.
class WeatherService extends BaseService {
  WeatherService(super.client);

  /// UC2.1: toạ độ -> địa điểm hành chính gần nhất.
  Future<LocationModel> resolveLocation(double lat, double lon) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<LocationModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.resolveLocation,
          queryParameters: {'lat': lat, 'lon': lon},
        ),
      ),
    );
    return LocationModel.fromJson(_data(result.data!));
  }

  /// UC2.3: dự báo theo giờ.
  Future<HourlyForecastModel> getHourly(
    String locationId, {
    int hours = 24,
  }) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<HourlyForecastModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.hourlyForecast,
          queryParameters: {'locationId': locationId, 'hours': hours},
        ),
      ),
    );
    return HourlyForecastModel.fromJson(_data(result.data!));
  }

  /// UC2.4: dự báo theo ngày.
  Future<DailyForecastModel> getDaily(
    String locationId, {
    int days = 7,
  }) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<DailyForecastModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.dailyForecast,
          queryParameters: {'locationId': locationId, 'days': days},
        ),
      ),
    );
    return DailyForecastModel.fromJson(_data(result.data!));
  }

  Map<String, dynamic> _data(Map<String, dynamic> body) =>
      (body['data'] as Map<String, dynamic>?) ?? body;

  RequestOptions _setStreamType<T>(RequestOptions r) {
    if (T != dynamic &&
        !(r.responseType == ResponseType.bytes ||
            r.responseType == ResponseType.stream)) {
      r.responseType = T == String ? ResponseType.plain : ResponseType.json;
    }
    return r;
  }
}
