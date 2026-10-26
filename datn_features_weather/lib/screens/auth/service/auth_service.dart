import 'package:datn_utilities/index.dart';

import '../model/auth_session_model.dart';

/// Service đăng nhập / đăng ký (authen-service qua api-gateway), cùng endpoint với
/// `services/authApi.js` của web. Phản hồi bọc ApiResponse {success, message, data}.
class AuthService extends BaseService {
  AuthService(super.client);

  /// POST /auth/login `{ identifier, password }`: identifier là email hoặc SĐT.
  Future<AuthSessionModel> login(String identifier, String password) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<AuthSessionModel>(
        Options(method: 'POST').compose(
          client.options,
          UrlDatn.authLogin,
          data: {'identifier': identifier, 'password': password},
        ),
      ),
    );
    return AuthSessionModel.fromJson(_data(result.data!));
  }

  /// POST /auth/oauth2/google/token `{ idToken }`: Google ID token từ Google
  /// Sign-In trên thiết bị; trả cặp token giống /auth/login.
  Future<AuthSessionModel> loginWithGoogle(String idToken) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<AuthSessionModel>(
        Options(method: 'POST').compose(
          client.options,
          UrlDatn.authGoogleToken,
          data: {'idToken': idToken},
        ),
      ),
    );
    return AuthSessionModel.fromJson(_data(result.data!));
  }

  /// POST /auth/register: tạo tài khoản và trả luôn cặp token.
  Future<AuthSessionModel> register(RegisterRequestModel request) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<AuthSessionModel>(
        Options(method: 'POST').compose(
          client.options,
          UrlDatn.authRegister,
          data: request.toJson(),
        ),
      ),
    );
    return AuthSessionModel.fromJson(_data(result.data!));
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
