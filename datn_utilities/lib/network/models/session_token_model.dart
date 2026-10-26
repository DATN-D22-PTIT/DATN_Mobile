/// Cặp token trả về từ `POST /auth/refresh` (bọc ApiResponse {success, message, data}).
class SessionTokenModel {
  final String accessToken;
  final String? refreshToken;

  const SessionTokenModel({required this.accessToken, this.refreshToken});

  factory SessionTokenModel.fromJson(Map<String, dynamic> json) {
    return SessionTokenModel(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String?,
    );
  }

  /// Bóc `data` của ApiResponse nếu có.
  factory SessionTokenModel.fromResponse(Map<String, dynamic> body) {
    final dynamic data = body['data'];
    return SessionTokenModel.fromJson(
      data is Map<String, dynamic> ? data : body,
    );
  }
}
