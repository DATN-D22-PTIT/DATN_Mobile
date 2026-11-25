import 'package:datn_utilities/index.dart';

import '../model/account_activity_model.dart';
import '../model/account_request_model.dart';
import '../model/account_user_model.dart';

class AccountService extends BaseService {
  AccountService(super.client);

  /// GET /auth/me
  Future<AccountUserModel> getMe() async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<AccountUserModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.authMe,
        ),
      ),
    );
    return AccountUserModel.fromJson(_data(result.data!));
  }

  /// PUT /auth/me: cập nhật họ tên, SĐT, đơn vị; trả hồ sơ sau khi lưu.
  Future<AccountUserModel> updateProfile(
      UpdateProfileRequestModel request) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<AccountUserModel>(
        Options(method: 'PUT').compose(
          client.options,
          UrlDatn.authMe,
          data: request.toJson(),
        ),
      ),
    );
    return AccountUserModel.fromJson(_data(result.data!));
  }

  /// POST /auth/change-password: thu hồi mọi phiên cũ, trả cặp token mới.
  Future<SessionTokenModel> changePassword(
      ChangePasswordRequestModel request) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<SessionTokenModel>(
        Options(method: 'POST').compose(
          client.options,
          UrlDatn.authChangePassword,
          data: request.toJson(),
        ),
      ),
    );
    return SessionTokenModel.fromResponse(result.data!);
  }

  /// GET /auth/me/audit-logs: lịch sử hoạt động của chính người dùng, mới nhất trước.
  Future<AccountActivityPageModel> getActivities(
      AccountActivityQuery query) async {
    final result = await client.fetch<Map<String, dynamic>>(
      _setStreamType<AccountActivityPageModel>(
        Options(method: 'GET').compose(
          client.options,
          UrlDatn.authMyAuditLogs,
          queryParameters: query.toQuery(),
        ),
      ),
    );
    return AccountActivityPageModel.fromJson(_data(result.data!));
  }

  /// POST /auth/logout
  Future<void> logout(String refreshToken) async {
    await client.fetch<Map<String, dynamic>>(
      _setStreamType<void>(
        Options(method: 'POST').compose(
          client.options,
          UrlDatn.authLogout,
          data: {'refreshToken': refreshToken},
        ),
      ),
    );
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
