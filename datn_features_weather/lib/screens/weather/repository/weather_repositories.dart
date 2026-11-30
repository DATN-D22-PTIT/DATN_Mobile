import 'package:datn_utilities/index.dart';

import '../model/compare_model.dart';
import '../model/forecast_model.dart';
import '../model/location_model.dart';
import '../model/weather_model.dart';
import '../service/weather_service.dart';

class WeatherRepositories extends BaseRepository<WeatherService> {
  WeatherRepositories(super.service);

  Status statusWeather = Status.none;
  WeatherModel? weather;
  String locationLabel = '';

  /// So sánh hôm qua / hôm nay; tải riêng, lỗi thì chỉ ẩn thẻ.
  CompareModel? compare;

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
      _loadCompare(location.locationId);
    }
  }

  Future<void> _loadCompare(String locationId) async {
    compare = null;
    try {
      final CompareModel result = await service.getCompare(locationId);
      compare = result.hasData ? result : null;
    } catch (_) {
      compare = null;
    }
    notifyListeners();
  }
}
