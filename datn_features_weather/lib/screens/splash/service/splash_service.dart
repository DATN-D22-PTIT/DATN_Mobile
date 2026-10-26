import 'package:datn_utilities/index.dart';

/// Service kiểm tra phiên đăng nhập lúc mở app (authen-service qua api-gateway).
///
/// Token, 403 (hết hạn -> refresh -> gọi lại) và 401 do `AuthInterceptor` xử lý.
class SplashService extends BaseService {
  SplashService(super.client);

  /// GET /auth/me: chỉ dùng để xác nhận phiên còn hiệu lực.
  Future<void> checkSession() async {
    await client.fetch<Map<String, dynamic>>(
      _setStreamType<Map<String, dynamic>>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.authMe,
        ),
      ),
    );
  }

  RequestOptions _setStreamType<T>(RequestOptions r) {
    if (T != dynamic &&
        !(r.responseType == ResponseType.bytes ||
            r.responseType == ResponseType.stream)) {
      r.responseType = T == String ? ResponseType.plain : ResponseType.json;
    }
    return r;
  }
}
