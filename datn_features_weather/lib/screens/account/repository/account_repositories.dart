import 'package:datn_utilities/index.dart';

import '../model/account_user_model.dart';
import '../service/account_service.dart';

class AccountRepositories extends BaseRepository<AccountService> {
  AccountRepositories(super.service);

  Status statusAccount = Status.none;
  AccountUserModel? user;

  bool loggingOut = false;

  Future<void> loadAccount() async {
    startLoading(() => statusAccount = Status.loading);
    try {
      if (await TokenStorage.accessToken() == null) {
        await SessionManager.expire();
        return;
      }
      user = await service.getMe();
      finishLoading(() => statusAccount = Status.loaded);
    } on DioException catch (e) {
      if (ApiStatusCode.isSessionError(
          e.response?.statusCode, e.response?.data)) return;
      final Object? data = e.response?.data;
      final Object? message = data is Map ? data['message'] : null;
      errorMessage = message is String && message.isNotEmpty
          ? message
          : LocaleKeys.accountLoadError;
      receivedError(() => statusAccount = Status.error);
    } catch (_) {
      errorMessage = LocaleKeys.accountLoadError;
      receivedError(() => statusAccount = Status.error);
    }
  }

  /// Hồ sơ mới sau khi sửa ở màn Thông tin cá nhân.
  void updateUser(AccountUserModel value) {
    user = value;
    notifyListeners();
  }

  /// Tải lại hồ sơ mà không hiện trạng thái tải (giữ nội dung đang hiển thị).
  Future<void> refreshUser() async {
    try {
      user = await service.getMe();
      notifyListeners();
    } catch (_) {
      // Giữ hồ sơ cũ; lỗi phiên đã được SessionManager xử lý.
    }
  }

  Future<void> logout() async {
    if (loggingOut) return;
    loggingOut = true;
    notifyListeners();
    final String? refresh = await TokenStorage.refreshToken();
    if (refresh != null) {
      try {
        await service.logout(refresh);
      } on DioException catch (e) {
        errorMessage = e.message;
      }
    }
    loggingOut = false;
    await SessionManager.end(expired: false);
  }
}
