import 'package:datn_utilities/index.dart';

import '../model/account_request_model.dart';
import '../model/account_user_model.dart';
import '../service/account_service.dart';
import 'account_api_error.dart';

/// Thông tin cá nhân (UC6.1): sửa họ tên, SĐT, đơn vị; email và vai trò chỉ xem.
class AccountProfileRepositories extends BaseRepository<AccountService> {
  AccountProfileRepositories(super.service, this.user);

  static const String fieldFullName = 'fullName';
  static const String fieldPhone = 'phone';
  static const String fieldOrganization = 'organization';

  static const int fullNameMax = 150;
  static const int organizationMax = 255;
  static final RegExp _phonePattern = RegExp(r'^(\+84|84|0)(3|5|7|8|9)\d{8}$');
  static final RegExp _phoneNoise = RegExp(r'[\s.\-()]');

  AccountUserModel user;
  Status statusSave = Status.none;
  Map<String, String> fieldErrors = {};
  String? formError;

  /// Hồ sơ đã lưu thành công trong phiên này (màn Tài khoản cập nhật lại).
  bool saved = false;

  void clearFieldError(String field) {
    if (!fieldErrors.containsKey(field) && formError == null) return;
    fieldErrors = Map.of(fieldErrors)..remove(field);
    formError = null;
    notifyListeners();
  }

  /// true khi lưu thành công; [user] là hồ sơ mới từ backend.
  Future<bool> save({
    required String fullName,
    required String phone,
    required String organization,
  }) async {
    final String name = fullName.trim();
    final String tel = phone.trim();
    final String org = organization.trim();
    final Map<String, String> errors = {
      if (name.isEmpty)
        fieldFullName: LocaleKeys.accountFullNameRequired
      else if (name.length > fullNameMax)
        fieldFullName: LocaleKeys.accountFullNameTooLong,
      if (tel.isNotEmpty &&
          !_phonePattern.hasMatch(tel.replaceAll(_phoneNoise, '')))
        fieldPhone: LocaleKeys.accountPhoneInvalid,
      if (org.length > organizationMax)
        fieldOrganization: LocaleKeys.accountOrganizationTooLong,
    };
    fieldErrors = errors;
    formError = null;
    if (errors.isNotEmpty) {
      notifyListeners();
      return false;
    }

    startLoading(() => statusSave = Status.loading);
    try {
      user = await service.updateProfile(
        UpdateProfileRequestModel(
          fullName: name,
          phone: tel.isEmpty ? null : tel.replaceAll(_phoneNoise, ''),
          organization: org.isEmpty ? null : org,
        ),
      );
      saved = true;
      finishLoading(() => statusSave = Status.loaded);
      return true;
    } catch (e) {
      if (AccountApiError.isSession(e)) {
        // Phiên hết: SessionManager đã về Đăng nhập; chỉ cần tắt HUD.
        receivedError(() => statusSave = Status.error);
        return false;
      }
      final AccountApiError error = AccountApiError.from(e);
      fieldErrors = error.fields;
      formError = error.fields.isEmpty ? error.message : null;
      errorMessage = error.message;
      receivedError(() => statusSave = Status.error);
      return false;
    }
  }
}
