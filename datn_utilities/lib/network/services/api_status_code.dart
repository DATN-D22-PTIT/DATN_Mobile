/// Mã HTTP dùng chung toàn hệ thống (quy ước với backend, giống
/// `constants/authErrors.js` của web).
///
/// - 403 [tokenExpired]: CHỈ khi access token HẾT HẠN -> `AuthInterceptor` tự
///   làm mới bằng refresh token rồi gọi lại request.
/// - 401 [unauthorized]: phân biệt bằng `code` trong body:
///   - thiếu / sai token -> cũng thử làm mới token; không được thì kết thúc phiên.
///   - [forbiddenCode] (không đủ quyền), [accountLockedCode] (tài khoản bị khoá):
///     không do token -> trả lỗi cho repository, KHÔNG làm mới / đăng xuất.
class ApiStatusCode {
  ApiStatusCode._();

  static const int badRequest = 400;
  static const int unauthorized = 401;
  static const int tokenExpired = 403;

  /// 401 khi đã đăng nhập nhưng không đủ quyền (sai vai trò / không phải chủ sở hữu).
  static const String forbiddenCode = 'error.forbidden';

  /// 401 khi tài khoản bị khoá.
  static const String accountLockedCode = 'auth.account.locked';

  /// 401 không phải do token: làm mới token cũng không hết lỗi.
  static const Set<String> noRefreshCodes = {forbiddenCode, accountLockedCode};

  /// `code` trong body lỗi của backend `{ code, message }`.
  static String? errorCode(Object? data) {
    if (data is! Map) return null;
    final Object? code = data['code'];
    return code is String ? code : null;
  }

  /// 401 không do token ([noRefreshCodes]).
  static bool isNonTokenAuthError(int? status, Object? data) =>
      status == unauthorized && noRefreshCodes.contains(errorCode(data));

  /// 401 không đủ quyền ([forbiddenCode]).
  static bool isForbidden(int? status, Object? data) =>
      status == unauthorized && errorCode(data) == forbiddenCode;

  /// Lỗi phiên đăng nhập (đã được `AuthInterceptor` / `SessionManager` xử lý):
  /// 403, hoặc 401 do token. Truyền [data] (body lỗi) để loại 401 không do token;
  /// thiếu [data] thì mọi 401 đều coi là lỗi phiên.
  static bool isSessionError(int? status, [Object? data]) =>
      status == tokenExpired ||
      (status == unauthorized && !isNonTokenAuthError(status, data));
}
