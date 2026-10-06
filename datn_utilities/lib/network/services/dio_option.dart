import 'package:dio/dio.dart';

import '../../resources/api_url.dart';

/// Khởi tạo [Dio] dùng chung cho toàn bộ feature.
class DioClient {
  DioClient._();

  static Dio createDio({String? baseUrl, bool xFormUrl = false}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? UrlDatn.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 25),
        responseType: ResponseType.json,
        contentType: xFormUrl
            ? Headers.formUrlEncodedContentType
            : Headers.jsonContentType,
        headers: const {'Accept-Language': 'vi'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, handler) {
          return handler.next(e);
        },
      ),
    );

    return dio;
  }
}
