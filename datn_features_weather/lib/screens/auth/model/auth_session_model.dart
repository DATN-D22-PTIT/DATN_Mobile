/// Phản hồi đăng nhập / đăng ký của authen-service (POST /auth/login,
/// POST /auth/register, POST /auth/oauth2/google/token): `{ accessToken, refreshToken, user }`.
class AuthSessionModel {
  final String accessToken;
  final String? refreshToken;

  const AuthSessionModel({required this.accessToken, this.refreshToken});

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String?,
    );
  }
}

/// Body POST /auth/register (cùng trường với `RegisterForm` của web).
class RegisterRequestModel {
  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
  final String? phone;
  final String? organization;

  const RegisterRequestModel({
    required this.fullName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    this.phone,
    this.organization,
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'organization': organization,
        'password': password,
        'confirmPassword': confirmPassword,
      };
}
