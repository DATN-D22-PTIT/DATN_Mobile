import 'package:datn_utilities/index.dart';

import '../model/map_config_model.dart';
import '../model/map_advisory_model.dart';
import '../model/map_place_model.dart';
import '../model/map_simulation_model.dart';
import '../model/map_weather_model.dart';
import '../model/province_boundary_model.dart';

class WeatherMapService extends BaseService {
  WeatherMapService(super.client);

  /// GET /map/advisories: cảnh báo thật, cùng nguồn với web.
  Future<MapAdvisoriesModel> getAdvisories() async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<MapAdvisoriesModel>(Options(method: 'GET')
          .compose(client.options, UrlDatn.mapAdvisories)),
    );
    return MapAdvisoriesModel.fromJson(_data(result.data!));
  }

  /// GET /map/config
  Future<MapConfigModel> getConfig() async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<MapConfigModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.mapConfig,
        ),
      ),
    );
    return MapConfigModel.fromJson(_data(result.data!));
  }

  /// GET /map/boundaries/provinces
  Future<ProvinceBoundariesModel> getProvinceBoundaries() async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<ProvinceBoundariesModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.mapProvinceBoundaries,
        ),
      ),
    );
    return ProvinceBoundariesModel.fromJson(result.data!);
  }

  /// GET /map/boundaries/provinces/{code}/communes
  Future<CommuneBoundariesModel> getCommuneBoundaries(
      String provinceCode) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<CommuneBoundariesModel>(
        Options(
          method: 'GET',
          receiveTimeout: const Duration(seconds: 20),
        ).compose(
          client.options,
          UrlDatn.mapCommuneBoundaries(provinceCode),
        ),
      ),
    );
    return CommuneBoundariesModel.fromJson(provinceCode, result.data!);
  }

  /// GET /map/weather?layer=&level=&time= ([time] null = hiện tại; ISO giờ dự báo).
  Future<LayerValuesModel> getLayerWeather(
    String layer, {
    bool commune = false,
    String? province,
    String? time,
  }) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<LayerValuesModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.mapWeather,
          queryParameters: {
            'layer': layer,
            'level': commune ? 'commune' : 'province',
            if (commune && province != null) 'province': province,
            if (time != null) 'time': time,
          },
        ),
      ),
    );
    return LayerValuesModel.fromJson(_data(result.data!));
  }

  /// GET /map/weather/times: các mốc giờ dự báo (bắt đầu từ giờ hiện tại).
  Future<List<String>> getWeatherTimes() async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<Map<String, dynamic>>(
        Options(method: 'GET').compose(client.options, UrlDatn.mapWeatherTimes),
      ),
    );
    final dynamic times = _data(result.data!)['times'];
    return times is List
        ? [
            for (final dynamic t in times)
              if (t is String) t,
          ]
        : const [];
  }

  /// GET /map/weather/all?level=province
  Future<AllWeatherModel> getAllWeather() async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<AllWeatherModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.mapWeatherAll,
          queryParameters: {'level': 'province'},
        ),
      ),
    );
    return AllWeatherModel.fromJson(_data(result.data!));
  }

  /// GET /geo/search/suggest
  Future<SearchResponseModel> suggest(
    String query, {
    int limit = 8,
    double? lat,
    double? lon,
    bool localOnly = false,
  }) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<SearchResponseModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.geoSuggest,
          queryParameters: {
            'q': query,
            'limit': limit,
            if (localOnly) 'source': 'local',
            if (lat != null && lon != null) ...{
              'lat': double.parse(lat.toStringAsFixed(3)),
              'lon': double.parse(lon.toStringAsFixed(3)),
            },
          },
        ),
      ),
    );
    return SearchResponseModel.fromJson(_data(result.data!));
  }

  /// GET /geo/search
  Future<SearchResponseModel> search(String query, {int limit = 10}) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<SearchResponseModel>(
        Options(
          method: 'GET',
          receiveTimeout: const Duration(seconds: 20),
        ).compose(
          client.options,
          UrlDatn.geoSearch,
          queryParameters: {'q': query, 'limit': limit},
        ),
      ),
    );
    return SearchResponseModel.fromJson(_data(result.data!));
  }

  /// GET /geo/reverse
  Future<ReverseGeocodeModel> reverse(double lat, double lon) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<ReverseGeocodeModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.geoReverse,
          queryParameters: {'lat': lat, 'lon': lon},
        ),
      ),
    );
    return ReverseGeocodeModel.fromJson(_data(result.data!));
  }

  /// POST /geo/my-location
  Future<ReverseGeocodeModel> myLocation(
    double lat,
    double lon, {
    int? accuracy,
  }) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<ReverseGeocodeModel>(
        Options(method: 'POST').compose(
          client.options,
          UrlDatn.geoMyLocation,
          data: {
            'lat': lat,
            'lon': lon,
            if (accuracy != null) 'accuracy': accuracy,
            'source': 'GPS',
          },
        ),
      ),
    );
    return ReverseGeocodeModel.fromJson(_data(result.data!));
  }

  // ---- Mô phỏng What-if (simulation-service, RESEARCHER / ADMIN) ----

  /// GET /simulation/params: khoảng chỉnh của 6 tham số.
  Future<Map<String, SimulationParamSpec>> getSimulationParams() async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<Map<String, dynamic>>(
          Options(method: 'GET').compose(client.options, UrlDatn.simParams)),
    );
    final Object? list = result.data?['data'];
    return {
      if (list is List)
        for (final Object? e in list)
          if (SimulationParamSpec.tryParse(e) case final SimulationParamSpec s)
            s.key: s,
    };
  }

  /// GET /simulation/availability: có model + máy chủ AI để chạy không.
  Future<SimulationAvailability> getSimulationAvailability() async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<Map<String, dynamic>>(Options(method: 'GET')
          .compose(client.options, UrlDatn.simAvailability)),
    );
    return SimulationAvailability.fromJson(_data(result.data!));
  }

  /// POST /simulation/scenarios (vùng PROVINCE) -> id kịch bản.
  Future<String> createSimulationScenario({
    required String name,
    required String regionCode,
    required DateTime start,
    required int hours,
    required Map<String, double> adjustedParams,
  }) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<Map<String, dynamic>>(Options(method: 'POST').compose(
        client.options,
        UrlDatn.simScenarios,
        data: {
          'name': name,
          'area': {'type': 'PROVINCE', 'regionCode': regionCode},
          'period': {'start': start.toUtc().toIso8601String(), 'hours': hours},
          'adjustedParams': adjustedParams,
        },
      )),
    );
    return _data(result.data!)['id'] as String;
  }

  /// POST /simulation/scenarios/{id}/runs -> phiên QUEUED.
  Future<SimulationSessionModel> runSimulationScenario(
      String scenarioId) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<Map<String, dynamic>>(Options(method: 'POST').compose(
          client.options, UrlDatn.simRunScenario(scenarioId),
          data: const <String, dynamic>{})),
    );
    return SimulationSessionModel.fromJson(_data(result.data!));
  }

  /// GET /simulation/sessions/{id}: trạng thái + tiến độ.
  Future<SimulationSessionModel> getSimulationSession(String id,
      {CancelToken? cancelToken}) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<Map<String, dynamic>>(Options(method: 'GET').compose(
          client.options, UrlDatn.simSession(id),
          cancelToken: cancelToken)),
    );
    return SimulationSessionModel.fromJson(_data(result.data!));
  }

  /// GET /simulation/sessions/{id}/results/{regionCode}: kết quả theo giờ.
  Future<SimulationSeriesModel> getSimulationSeries(
      String id, String regionCode) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<Map<String, dynamic>>(Options(method: 'GET')
          .compose(client.options, UrlDatn.simSessionRegion(id, regionCode))),
    );
    return SimulationSeriesModel.fromJson(_data(result.data!));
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
