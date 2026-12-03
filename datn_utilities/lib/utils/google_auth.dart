import 'package:google_sign_in/google_sign_in.dart';

/// Google Sign-In native trên thiết bị: lấy Google ID token gửi lên
/// `POST /auth/oauth2/google/token` (authen-service tự xác minh).
///
/// - Android: `serverClientId` = client **Web** -> `aud` của ID token là client
///   Web, backend chấp nhận sẵn (`GOOGLE_CLIENT_ID`).
/// - iOS: client iOS lấy từ `GIDClientID` (Info.plist) -> `aud` là client iOS,
///   backend cần thêm vào `GOOGLE_ALLOWED_AUDIENCES`.
class GoogleAuth {
  GoogleAuth._();

  /// OAuth client loại Web (client_type 3 trong `google-services.json`), phải
  /// trùng `GOOGLE_CLIENT_ID` của authen-service.
  static const String serverClientId =
      '304448772476-au56fm40msg9tg8pdol1m094e738o02r.apps.googleusercontent.com';

  static Future<void>? _init;

  static Future<void> _ensureInitialized() => _init ??= GoogleSignIn.instance
          .initialize(serverClientId: serverClientId)
          .catchError((Object e) {
        _init = null;
        throw e;
      });

  /// Mở hộp chọn tài khoản Google, trả ID token; null khi người dùng huỷ.
  /// Lỗi khác (cấu hình sai, không có Google Play services...) ném ra ngoài.
  static Future<String?> idToken() async {
    await _ensureInitialized();
    try {
      final GoogleSignInAccount account =
          await GoogleSignIn.instance.authenticate();
      final String? token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw const GoogleSignInException(
          code: GoogleSignInExceptionCode.unknownError,
          description: 'Google không trả ID token',
        );
      }
      return token;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  /// Đăng xuất khỏi Google trên thiết bị để lần sau được chọn lại tài khoản.
  /// Không bao giờ ném lỗi (đăng xuất app không phụ thuộc Google).
  static Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
