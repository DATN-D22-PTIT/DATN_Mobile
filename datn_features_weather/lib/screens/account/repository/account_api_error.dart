import 'package:datn_utilities/index.dart';

/// Lỗi form từ backend `{ message, errors: { field: message } }` (giống
/// `getErrorMessage` / `getFieldErrors` của web).
class AccountApiError {
  final String message;
  final Map<String, String> fields;

  const AccountApiError(this.message, [this.fields = const {}]);

  factory AccountApiError.from(Object error) {
    if (error is! DioException) return const AccountApiError(LocaleKeys.commonError);
    final dynamic data = error.response?.data;
    String? message;
    Map<String, String> fields = const {};
    if (data is Map) {
      final dynamic text = data['message'];
      if (text is String && text.trim().isNotEmpty) message = text;
      final dynamic errors = data['errors'];
      if (errors is Map) {
        fields = {
          for (final MapEntry<dynamic, dynamic> e in errors.entries)
            if (e.value != null) e.key.toString(): e.value.toString(),
        };
      }
    }
    if (message == null && error.response == null) {
      final bool timeout = error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout;
      message = timeout ? LocaleKeys.authTimeout : LocaleKeys.authNetworkError;
    }
    return AccountApiError(message ?? LocaleKeys.commonError, fields);
  }

  /// Lỗi phiên (403 hết hạn / 401 do token): SessionManager đã đưa về Đăng nhập.
  static bool isSession(Object error) =>
      error is DioException &&
      ApiStatusCode.isSessionError(error.response?.statusCode, error.response?.data);
}
