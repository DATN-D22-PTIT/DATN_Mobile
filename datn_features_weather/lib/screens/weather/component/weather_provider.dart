import 'package:datn_utilities/index.dart';

import '../model/forecast_model.dart';
import '../model/location_model.dart';
import '../model/weather_model.dart';
import 'weather_service.dart';

/// Provider màn Dự báo: định vị -> resolve địa điểm -> tải dự báo giờ + ngày.
class WeatherProvider extends BaseRepository<WeatherService> {
  WeatherProvider(super.service);

  Status statusWeather = Status.none;
  WeatherModel? weather;
  String locationLabel = '';

  Future<void> loadForecast() async {
    startLoading(() => statusWeather = Status.loading);
    try {
      final position = await LocationHelper.getCurrentPosition();
      final location = await service.resolveLocation(
        position.latitude,
        position.longitude,
      );
      await _fetchForecast(location);
    } on LocationException catch (e) {
      errorMessage = e.message;
      receivedError(() => statusWeather = Status.error);
    } on DioException catch (e) {
      errorMessage = e.message ?? e.toString();
      receivedError(() => statusWeather = Status.error);
    } catch (e) {
      errorMessage = e.toString();
      receivedError(() => statusWeather = Status.error);
    }
  }

  Future<void> retry() => loadForecast();

  Future<void> _fetchForecast(LocationModel location) async {
    final responses = await Future.wait<Object>([
      service.getHourly(location.locationId),
      service.getDaily(location.locationId),
    ]);
    final hourly = responses[0] as HourlyForecastModel;
    final daily = responses[1] as DailyForecastModel;

    final model = WeatherModel.fromResponses(
      location: location,
      hourly: hourly,
      daily: daily,
    );
    locationLabel = location.displayName;
    weather = model;

    if (!model.hasData || model.isNoData) {
      receivedNoData(() => statusWeather = Status.noData);
    } else {
      finishLoading(() => statusWeather = Status.loaded);
    }
  }
}
