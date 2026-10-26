/// Body PUT /auth/me (UpdateProfileRequest): email không đổi được qua API này.
class UpdateProfileRequestModel {
  final String fullName;
  final String? phone;
  final String? organization;

  const UpdateProfileRequestModel({
    required this.fullName,
    this.phone,
    this.organization,
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'phone': phone,
        'organization': organization,
      };
}

/// Body POST /auth/change-password: [currentPassword] null khi đặt mật khẩu lần
/// đầu (tài khoản Google / OTP chưa có mật khẩu).
class ChangePasswordRequestModel {
  final String? currentPassword;
  final String newPassword;
  final String confirmPassword;

  const ChangePasswordRequestModel({
    this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      };
}

/// Tham số lọc GET /auth/me/audit-logs.
class AccountActivityQuery {
  final String? action;
  final DateTime? from;
  final DateTime? to;
  final int page;
  final int size;

  const AccountActivityQuery({
    this.action,
    this.from,
    this.to,
    this.page = 0,
    this.size = 20,
  });

  Map<String, dynamic> toQuery() => {
        if (action != null) 'action': action,
        if (from != null) 'from': from!.toUtc().toIso8601String(),
        if (to != null) 'to': to!.toUtc().toIso8601String(),
        'page': page,
        'size': size,
      };
}
