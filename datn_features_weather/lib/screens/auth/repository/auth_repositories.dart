import 'package:datn_utilities/index.dart';

import '../model/auth_session_model.dart';
import '../service/auth_service.dart';

/// Repository Đăng nhập / Đăng ký (extends BaseRepository: gọi service + giữ state).
///
/// Kiểm tra dữ liệu giống `validators.js` của web trước khi gọi API; lỗi backend
/// `{ message, errors: { field: message } }` hiển thị dưới từng ô và phía trên nút.
class AuthRepositories extends BaseRepository<AuthService> {
  AuthRepositories(super.service);

  static const int passwordMinLength = 8;
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _phonePattern = RegExp(r'^(\+84|84|0)(3|5|7|8|9)\d{8}$');
  static final RegExp _phoneNoise = RegExp(r'[\s.\-()]');
  static final RegExp _letter = RegExp(r'[A-Za-z]');
  static final RegExp _digit = RegExp(r'\d');

  static const String fieldIdentifier = 'identifier';
  static const String fieldPassword = 'password';
  static const String fieldFullName = 'fullName';
  static const String fieldEmail = 'email';
  static const String fieldConfirmPassword = 'confirmPassword';
  static const String fieldAcceptTerms = 'acceptTerms';

  Status statusLogin = Status.none;
  Status statusRegister = Status.none;

  /// Lỗi theo từng ô nhập (khoá = tên trường của API).
  Map<String, String> fieldErrors = {};

  /// Lỗi chung của form (sai mật khẩu, mất mạng...).
  String? formError;

  void clearFieldError(String field) {
    if (!fieldErrors.containsKey(field) && formError == null) return;
    fieldErrors = Map.of(fieldErrors)..remove(field);
    formError = null;
    notifyListeners();
  }

  /// Đăng nhập; true khi thành công (token đã lưu theo [remember]).
  Future<bool> login({
    required String identifier,
    required String password,
    required bool remember,
  }) async {
    final String id = identifier.trim();
    final Map<String, String> errors = {
      if (id.isEmpty)
        fieldIdentifier: LocaleKeys.authIdentifierRequired
      else if (!_isEmail(id) && !_isPhone(id))
        fieldIdentifier: LocaleKeys.authIdentifierInvalid,
      if (password.isEmpty) fieldPassword: LocaleKeys.authPasswordRequired,
    };
    if (_rejectInvalid(errors)) return false;

    startLoading(() => statusLogin = Status.loading);
    try {
      final AuthSessionModel session = await service.login(id, password);
      await TokenStorage.save(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        persist: remember,
      );
      finishLoading(() => statusLogin = Status.loaded);
      return true;
    } on DioException catch (e) {
      _applyError(e);
      receivedError(() => statusLogin = Status.error);
      return false;
    } catch (_) {
      _applyMessage(LocaleKeys.commonError);
      receivedError(() => statusLogin = Status.error);
      return false;
    }
  }

  /// Đăng nhập bằng Google; true khi thành công. Người dùng huỷ chọn tài khoản
  /// -> false, không báo lỗi. Lỗi backend (ID token sai / hết hạn, tài khoản bị
  /// khoá...) hiển thị như đăng nhập mật khẩu.
  Future<bool> loginWithGoogle({required bool remember}) async {
    fieldErrors = {};
    formError = null;
    final String? idToken;
    try {
      idToken = await GoogleAuth.idToken();
    } catch (_) {
      _applyMessage(LocaleKeys.authGoogleFailed);
      receivedError(() => statusLogin = Status.error);
      return false;
    }
    if (idToken == null) {
      notifyListeners();
      return false;
    }

    startLoading(() => statusLogin = Status.loading);
    try {
      final AuthSessionModel session = await service.loginWithGoogle(idToken);
      await TokenStorage.save(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        persist: remember,
      );
      finishLoading(() => statusLogin = Status.loaded);
      return true;
    } on DioException catch (e) {
      await GoogleAuth.signOut();
      _applyError(e);
      receivedError(() => statusLogin = Status.error);
      return false;
    } catch (_) {
      await GoogleAuth.signOut();
      _applyMessage(LocaleKeys.commonError);
      receivedError(() => statusLogin = Status.error);
      return false;
    }
  }

  /// Đăng ký; true khi thành công (backend trả luôn token, coi như đã đăng nhập).
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required bool acceptTerms,
  }) async {
    final String name = fullName.trim();
    final String mail = email.trim();
    final Map<String, String> errors = {
      if (name.isEmpty) fieldFullName: LocaleKeys.authFullNameRequired,
      if (mail.isEmpty)
        fieldEmail: LocaleKeys.authEmailRequired
      else if (!_isEmail(mail))
        fieldEmail: LocaleKeys.authEmailInvalid,
      if (password.isEmpty)
        fieldPassword: LocaleKeys.authPasswordRequired
      else if (password.length < passwordMinLength)
        fieldPassword: LocaleKeys.authPasswordMinLength
      else if (!_letter.hasMatch(password) || !_digit.hasMatch(password))
        fieldPassword: LocaleKeys.authPasswordLettersDigits,
      if (confirmPassword != password)
        fieldConfirmPassword: LocaleKeys.authPasswordMismatch,
      if (!acceptTerms) fieldAcceptTerms: LocaleKeys.authAcceptTermsRequired,
    };
    if (_rejectInvalid(errors)) return false;

    startLoading(() => statusRegister = Status.loading);
    try {
      final AuthSessionModel session = await service.register(
        RegisterRequestModel(
          fullName: name,
          email: mail,
          password: password,
          confirmPassword: confirmPassword,
        ),
      );
      await TokenStorage.save(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        persist: true,
      );
      finishLoading(() => statusRegister = Status.loaded);
      return true;
    } on DioException catch (e) {
      _applyError(e);
      receivedError(() => statusRegister = Status.error);
      return false;
    } catch (_) {
      _applyMessage(LocaleKeys.commonError);
      receivedError(() => statusRegister = Status.error);
      return false;
    }
  }

  bool _rejectInvalid(Map<String, String> errors) {
    fieldErrors = errors;
    formError = null;
    if (errors.isEmpty) return false;
    notifyListeners();
    return true;
  }

  void _applyError(DioException e) {
    final dynamic data = e.response?.data;
    String? message;
    if (data is Map) {
      final dynamic text = data['message'];
      if (text is String && text.trim().isNotEmpty) message = text;
      final dynamic errors = data['errors'];
      if (errors is Map) {
        fieldErrors = {
          for (final MapEntry<dynamic, dynamic> entry in errors.entries)
            if (entry.value != null)
              entry.key.toString(): entry.value.toString(),
        };
      }
    }
    if (message == null && e.response == null) {
      final bool timeout = e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout;
      message = timeout ? LocaleKeys.authTimeout : LocaleKeys.authNetworkError;
    }
    _applyMessage(message ?? LocaleKeys.commonError);
  }

  void _applyMessage(String message) {
    formError = message;
    errorMessage = message;
  }

  static bool _isEmail(String value) => _emailPattern.hasMatch(value);

  static bool _isPhone(String value) =>
      _phonePattern.hasMatch(value.replaceAll(_phoneNoise, ''));
}
