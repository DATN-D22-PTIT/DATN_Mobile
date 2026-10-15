import 'package:datn_utilities/index.dart';

import '../model/map_config_model.dart';
import '../model/map_place_model.dart';
import '../model/map_weather_model.dart';
import '../model/province_boundary_model.dart';

/// Service gọi Module 1 (bản đồ + tìm kiếm địa điểm) qua api-gateway.
///
/// Cùng endpoint với `services/mapApi.js` và `services/geoApi.js` của web.
/// Các endpoint JSON bọc ApiResponse {success, message, data}; riêng GeoJSON
/// ranh giới trả JSON thô.
class WeatherMapService extends BaseService {
  WeatherMapService(super.client);

  /// GET /map/config: bản đồ nền, khung nhìn, thang màu các lớp.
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

  /// GET /map/boundaries/provinces: GeoJSON 34 tỉnh/thành (không bọc ApiResponse).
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

  /// GET /map/boundaries/provinces/{code}/communes: GeoJSON xã/phường của
  /// một tỉnh (không bọc ApiResponse).
  Future<CommuneBoundariesModel> getCommuneBoundaries(String provinceCode) async {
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

  /// GET /map/weather?layer=&level=: giá trị một lớp theo tỉnh, hoặc theo
  /// xã/phường của một tỉnh ([province] bắt buộc khi [commune] = true).
  Future<LayerValuesModel> getLayerWeather(
    String layer, {
    bool commune = false,
    String? province,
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
          },
        ),
      ),
    );
    return LayerValuesModel.fromJson(_data(result.data!));
  }

  /// GET /map/weather/all?level=province: toàn bộ chỉ số hiện tại của 34 tỉnh.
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

  /// GET /geo/search/suggest: gợi ý khi gõ. [localOnly] = chỉ kết quả nội bộ
  /// (trả trong vài ms, hiện ngay trong lúc chờ nguồn ngoài).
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

  /// GET /geo/search: tìm đầy đủ (thêm Nominatim) - chỉ gọi khi bấm tìm.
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

  /// GET /geo/reverse: toạ độ -> tỉnh/xã + thời tiết tại điểm.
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

  /// POST /geo/my-location: gửi vị trí GPS, trả về dữ liệu giống reverse.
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
