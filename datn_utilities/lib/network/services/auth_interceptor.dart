import 'package:dio/dio.dart';

import '../../resources/api_url.dart';
import '../../utils/session_manager.dart';
import '../../utils/token_storage.dart';
import '../models/session_token_model.dart';
import 'api_status_code.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(String baseUrl, {Dio? plainClient})
      : _plain = plainClient ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 25),
                contentType: Headers.jsonContentType,
                headers: const {'Accept-Language': 'vi'},
              ),
            );

  static const String _authHeader = 'Authorization';
  static const String _bearer = 'Bearer ';
  static const String _roleRetryKey = 'roleRefreshed';
  static const Set<String> _publicPaths = {
    UrlDatn.authLogin,
    UrlDatn.authRegister,
    UrlDatn.authGoogleToken,
    UrlDatn.authRefresh,
  };

  /// Dio không có interceptor: gọi /auth/refresh và gọi lại request.
  final Dio _plain;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublic(options) && !options.headers.containsKey(_authHeader)) {
      final String? access = await TokenStorage.accessToken();
      if (access != null) options.headers[_authHeader] = '$_bearer$access';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final RequestOptions request = err.requestOptions;
    if (_isPublic(request) || !request.headers.containsKey(_authHeader)) {
      return handler.next(err);
    }
    final int? status = err.response?.statusCode;
    final Object? body = err.response?.data;
    final bool roleRetry = ApiStatusCode.isForbidden(status, body) &&
        request.extra[_roleRetryKey] != true;
    if (!roleRetry && !ApiStatusCode.isSessionError(status, body)) {
      return handler.next(err);
    }
    if (roleRetry) request.extra[_roleRetryKey] = true;

    try {
      final String? access = await _freshAccessToken(request);
      if (access == null) {
        if (roleRetry) return handler.next(err);
        await SessionManager.expire();
        return handler.next(err);
      }
      request.headers[_authHeader] = '$_bearer$access';
      return handler.resolve(await _plain.fetch<dynamic>(request));
    } on DioException catch (e) {
      if (ApiStatusCode.isSessionError(
          e.response?.statusCode, e.response?.data)) {
        await SessionManager.expire();
      }
      return handler.next(e);
    }
  }


  Future<String?> _freshAccessToken(RequestOptions request) async {
    final String? current = await TokenStorage.accessToken();
    if (current != null && request.headers[_authHeader] != '$_bearer$current') {
      return current;
    }
    final String? refresh = await TokenStorage.refreshToken();
    if (refresh == null) return null;
    try {
      final Response<Map<String, dynamic>> result =
          await _plain.fetch<Map<String, dynamic>>(
        Options(method: 'POST').compose(
          _plain.options,
          UrlDatn.authRefresh,
          data: {'refreshToken': refresh},
        ),
      );
      final SessionTokenModel tokens =
          SessionTokenModel.fromResponse(result.data!);
      if (tokens.accessToken.isEmpty) return null;
      await TokenStorage.save(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return tokens.accessToken;
    } on DioException catch (e) {
      final int? status = e.response?.statusCode;
      if (status == ApiStatusCode.badRequest ||
          ApiStatusCode.isSessionError(status)) {
        return null;
      }
      rethrow;
    }
  }

  static bool _isPublic(RequestOptions options) =>
      _publicPaths.any((String path) => options.path.endsWith(path));
}
