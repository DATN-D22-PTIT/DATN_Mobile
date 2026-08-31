import 'package:datn_utilities/index.dart';
import '../model/weather_model.dart';
import '../service/weather_service.dart';

class WeatherRepository extends BaseRepository<WeatherService> {
  WeatherRepository(super.service);

  Status statusWeather = Status.none;
  WeatherModel? weather;
  String currentCity = "Hà Nội";

  Future<void> fetchWeather(String city) async {
    currentCity = city;
    startLoading(() {
      statusWeather = Status.loading;
    });
    try {
      final res = await service.getWeather(city);
      weather = res;
      finishLoading(() {
        statusWeather = Status.loaded;
      });
    } on DioException catch (e) {
      errorMessage = e.message ?? e.toString();
      receivedError(() {
        statusWeather = Status.error;
      });
    } catch (e) {
      errorMessage = e.toString();
      receivedError(() {
        statusWeather = Status.error;
      });
    }
  }

  void reset() {
    resetStatus();
    statusWeather = Status.none;
    weather = null;
    currentCity = "Hà Nội";
    notifyListeners();
  }
}
