import 'package:datn_utilities/index.dart';

import '../model/news_model.dart';

class NewsService extends BaseService {
  NewsService(super.client);

  /// GET /news/weather?limit=
  Future<NewsListModel> getWeatherNews({
    required int limit,
    CancelToken? cancelToken,
  }) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<NewsListModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.newsWeather,
          queryParameters: {'limit': limit},
          cancelToken: cancelToken,
        ),
      ),
    );
    return NewsListModel.fromJson(_data(result.data!));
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
