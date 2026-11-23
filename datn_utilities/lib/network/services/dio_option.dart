import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../resources/api_url.dart';
import 'auth_interceptor.dart';
import '../../utils/personal_preferences.dart';

class DioClient {
  DioClient._();

  static const String _startKey = '__apiStartUs';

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
        onRequest: (options, handler) {
          options.headers['Accept-Language'] =
              PersonalPreferences.instance.language;
          options.extra[_startKey] = DateTime.now().microsecondsSinceEpoch;
          _logRequest(options);
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _logResponse(response);
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          _logError(e);
          return handler.next(e);
        },
      ),
    );

    // Token + quy ước 403 = hết hạn cho mọi API của api-gateway.
    final String gatewayUrl = baseUrl ?? UrlDatn.baseUrl;
    if (gatewayUrl == UrlDatn.baseUrl) {
      dio.interceptors.add(AuthInterceptor(gatewayUrl));
    }

    return dio;
  }

  static void _logRequest(RequestOptions options) {
    if (!kDebugMode) return;
    debugPrint('[API] > ${options.method} ${options.uri}');
    if (options.data != null) {
      debugPrint('[API]   body: ${_masked(options.data)}');
    }
  }

  /// Không log mật khẩu / token (rules: security).
  static const Set<String> _sensitiveKeys = {
    'password',
    'confirmPassword',
    'currentPassword',
    'newPassword',
    'refreshToken',
    'accessToken',
    'idToken',
    'code',
  };

  static Object? _masked(Object? data) {
    if (data is! Map) return data;
    return {
      for (final MapEntry<dynamic, dynamic> e in data.entries)
        e.key: _sensitiveKeys.contains(e.key) ? '***' : e.value,
    };
  }

  static void _logResponse(Response<dynamic> response) {
    if (!kDebugMode) return;
    final RequestOptions options = response.requestOptions;
    debugPrint(
      '[API] < ${response.statusCode} ${options.method} ${options.uri}'
      '${_elapsed(options)}',
    );
  }

  static void _logError(DioException e) {
    if (!kDebugMode) return;
    final RequestOptions options = e.requestOptions;
    debugPrint(
      '[API] ! ${e.type.name} ${options.method} ${options.uri}'
      '${_elapsed(options)}'
      '${e.message != null ? ' - ${e.message}' : ''}',
    );
  }

  static String _elapsed(RequestOptions options) {
    final Object? start = options.extra[_startKey];
    if (start is! int) return '';
    final int micros = DateTime.now().microsecondsSinceEpoch - start;
    return ' (${(micros / 1000).toStringAsFixed(0)}ms)';
  }
}
