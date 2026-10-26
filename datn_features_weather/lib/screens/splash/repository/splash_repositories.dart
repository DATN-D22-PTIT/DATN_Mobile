import 'package:datn_utilities/index.dart';

import '../model/splash_session_model.dart';
import '../service/splash_service.dart';

/// Repository màn Khởi động: xác minh phiên đăng nhập trước khi vào app.
///
/// 1. Không có token -> Đăng nhập.
/// 2. GET /auth/me OK -> Dự báo. Access token hết hạn (403) được `AuthInterceptor`
///    tự làm mới và gọi lại.
/// 3. Làm mới thất bại / 401 -> `SessionManager` báo "phiên hết hạn" và về
///    Đăng nhập; repository không điều hướng thêm.
/// 4. Mất mạng / máy chủ lỗi -> trạng thái lỗi, hiện nút "Thử lại".
class SplashRepositories extends BaseRepository<SplashService> {
  SplashRepositories(super.service);

  Status statusSession = Status.none;
  SplashDestination destination = SplashDestination.login;

  Future<void> checkSession() async {
    startLoading(() => statusSession = Status.loading);
    try {
      if (!await TokenStorage.hasSession()) {
        _finish(SplashDestination.login);
        return;
      }
      if (await TokenStorage.accessToken() == null) {
        await SessionManager.expire();
        return;
      }
      await service.checkSession();
      _finish(SplashDestination.forecast);
    } on DioException catch (e) {
      // Lỗi phiên: SessionManager đã đưa về màn Đăng nhập.
      if (ApiStatusCode.isSessionError(
          e.response?.statusCode, e.response?.data)) return;
      // Tài khoản bị khoá: không vào được app, về Đăng nhập (đăng nhập lại sẽ báo khoá).
      if (ApiStatusCode.isNonTokenAuthError(
          e.response?.statusCode, e.response?.data)) {
        await SessionManager.end(expired: false);
        return;
      }
      errorMessage = _networkMessage(e);
      receivedError(() => statusSession = Status.error);
    } catch (_) {
      errorMessage = LocaleKeys.commonError;
      receivedError(() => statusSession = Status.error);
    }
  }

  void _finish(SplashDestination next) {
    destination = next;
    finishLoading(() => statusSession = Status.loaded);
  }

  static String _networkMessage(DioException e) {
    if (e.response != null) return LocaleKeys.commonError;
    final bool timeout = e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout;
    return timeout ? LocaleKeys.authTimeout : LocaleKeys.authNetworkError;
  }
}
