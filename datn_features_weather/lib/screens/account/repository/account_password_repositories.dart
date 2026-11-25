import 'package:datn_utilities/index.dart';

import '../model/account_request_model.dart';
import '../service/account_service.dart';
import 'account_api_error.dart';

/// Một yêu cầu mật khẩu trong danh sách kiểm tra (giống web PasswordTab).
class PasswordRule {
  final String label;
  final bool ok;
  final bool optional;

  const PasswordRule(this.label, this.ok, {this.optional = false});
}

/// Đổi mật khẩu (UC6.2). Tài khoản chưa có mật khẩu (Google / OTP) thì đặt mật
/// khẩu lần đầu, không cần mật khẩu hiện tại.
class AccountPasswordRepositories extends BaseRepository<AccountService> {
  AccountPasswordRepositories(super.service, {required this.hasPassword});

  static const int minLength = 8;
  static final RegExp _letter = RegExp(r'[A-Za-z]');
  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _special = RegExp(r'[^A-Za-z0-9]');

  final bool hasPassword;
  Status statusSave = Status.none;
  String? formError;

  bool get firstTime => !hasPassword;

  static List<PasswordRule> rules(String password, String confirm) => [
        PasswordRule(
            LocaleKeys.accountPasswordRuleLength, password.length >= minLength),
        PasswordRule(
            LocaleKeys.accountPasswordRuleLetter, _letter.hasMatch(password)),
        PasswordRule(
            LocaleKeys.accountPasswordRuleDigit, _digit.hasMatch(password)),
        PasswordRule(
          LocaleKeys.accountPasswordRuleSpecial,
          _special.hasMatch(password),
          optional: true,
        ),
        PasswordRule(
          LocaleKeys.accountPasswordRuleMatch,
          password.isNotEmpty && password == confirm,
        ),
      ];

  /// Đủ các yêu cầu bắt buộc (và có mật khẩu hiện tại khi không phải lần đầu).
  bool canSubmit(String current, String password, String confirm) =>
      rules(password, confirm).every((r) => r.ok || r.optional) &&
      (firstTime || current.isNotEmpty);

  void clearError() {
    if (formError == null) return;
    formError = null;
    notifyListeners();
  }

  /// true khi đổi / đặt thành công; token mới đã được lưu (các phiên khác bị thu hồi).
  Future<bool> submit({
    required String current,
    required String password,
    required String confirm,
  }) async {
    if (!canSubmit(current, password, confirm)) return false;
    formError = null;
    startLoading(() => statusSave = Status.loading);
    try {
      final SessionTokenModel tokens = await service.changePassword(
        ChangePasswordRequestModel(
          currentPassword: firstTime ? null : current,
          newPassword: password,
          confirmPassword: confirm,
        ),
      );
      if (tokens.accessToken.isNotEmpty) {
        await TokenStorage.save(
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
        );
      }
      finishLoading(() => statusSave = Status.loaded);
      return true;
    } catch (e) {
      if (!AccountApiError.isSession(e)) {
        final AccountApiError error = AccountApiError.from(e);
        formError = error.fields.values.isNotEmpty
            ? error.fields.values.first
            : error.message;
        errorMessage = formError;
      }
      receivedError(() => statusSave = Status.error);
      return false;
    }
  }
}
