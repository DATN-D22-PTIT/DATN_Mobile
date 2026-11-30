import 'package:dio/dio.dart';

import '../network/services/dio_option.dart';
import '../resources/api_url.dart';
import 'token_storage.dart';

class AccessRoles {
  AccessRoles._();

  static const String admin = 'ADMIN';
  static const String researcher = 'RESEARCHER';
  static const Duration _ttl = Duration(minutes: 1);

  static Future<List<String>> current({bool force = false}) async {
    final DateTime? at = TokenStorage.rolesCachedAt;
    final List<String>? cached = TokenStorage.rolesCache;
    if (!force &&
        cached != null &&
        at != null &&
        DateTime.now().difference(at) < _ttl) {
      return cached;
    }
    try {
      final Response<Map<String, dynamic>> res =
          await DioClient.createDio().get<Map<String, dynamic>>(UrlDatn.authMe);
      final Object? data = res.data?['data'];
      final Object? raw = data is Map ? data['roles'] : null;
      final List<String> roles = [
        if (raw is List)
          for (final Object? e in raw)
            if (e is String)
              e
            else if (e is Map && e['role'] is String)
              e['role'] as String,
      ];
      TokenStorage.rolesCache = roles;
      TokenStorage.rolesCachedAt = DateTime.now();
      return roles;
    } catch (_) {
      return TokenStorage.roles();
    }
  }

  static bool isAdmin(List<String> roles) => roles.contains(admin);

  /// Dữ liệu & AI.
  static bool canResearch(List<String> roles) =>
      roles.contains(admin) || roles.contains(researcher);
}
