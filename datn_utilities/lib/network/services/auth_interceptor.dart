import 'package:dio/dio.dart';

import '../../resources/api_url.dart';
import '../../utils/session_manager.dart';
import '../../utils/token_storage.dart';
import '../models/session_token_model.dart';
import 'api_status_code.dart';

/// Interceptor xác thực dùng chung cho mọi Dio tạo bởi `DioClient`.
///
/// - Gắn `Authorization: Bearer <accessToken>` (trừ login / register / Google / refresh).
/// - 403 ([ApiStatusCode.tokenExpired]) hoặc 401 do token, với request có token:
///   làm mới token bằng refresh token rồi gọi lại request; làm mới thất bại ->
///   [SessionManager.expire].
/// - 401 không do token ([ApiStatusCode.noRefreshCodes]: không đủ quyền, tài
///   khoản bị khoá): trả lỗi cho repository, giữ phiên.
/// - Mất mạng khi làm mới: giữ phiên, trả lỗi mạng cho repository.
///
/// `QueuedInterceptor`: nhiều request cùng hết hạn chỉ làm mới một lần.
class AuthInterceptor extends QueuedInterceptor {
  /// [plainClient]: chỉ dùng trong test (thay Dio gọi /auth/refresh và gọi lại).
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
    // 401 không đủ quyền / tài khoản bị khoá: trả lỗi luôn, giữ phiên.
    if (!ApiStatusCode.isSessionError(
        err.response?.statusCode, err.response?.data)) {
      return handler.next(err);
    }

    try {
      final String? access = await _freshAccessToken(request);
      if (access == null) {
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

  /// Access token mới: request khác đã làm mới thì dùng luôn, không thì gọi
  /// /auth/refresh. null = phiên không làm mới được.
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
