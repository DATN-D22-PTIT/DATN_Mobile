import 'dart:convert';

import 'personal_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lưu cặp token đăng nhập (access + refresh) của authen-service, như
/// `tokenStorage` của web.
///
/// "Ghi nhớ đăng nhập" bật: lưu vào máy (shared_preferences); tắt: chỉ giữ trong
/// bộ nhớ, tắt app là phải đăng nhập lại.
class TokenStorage {
  TokenStorage._();

  static const String _accessKey = 'auth.accessToken';
  static const String _refreshKey = 'auth.refreshToken';

  static bool _persist = true;
  static String? _memoryAccess;
  static String? _memoryRefresh;

  /// Vai trò lấy từ /auth/me (xem `AccessRoles`); đổi token / đăng xuất thì bỏ.
  static List<String>? rolesCache;
  static DateTime? rolesCachedAt;

  static Future<String?> accessToken() async =>
      _memoryAccess ??
      (await SharedPreferences.getInstance()).getString(_accessKey);

  static Future<String?> refreshToken() async =>
      _memoryRefresh ??
      (await SharedPreferences.getInstance()).getString(_refreshKey);

  /// Vai trò trong claim `roles` của access token hiện tại (rỗng nếu không đọc được).
  static Future<List<String>> roles() async {
    try {
      final List<String> parts = (await accessToken() ?? '').split('.');
      if (parts.length < 2) return const [];
      final Object? claims = jsonDecode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      final Object? roles = claims is Map ? claims['roles'] : null;
      return roles is List ? roles.whereType<String>().toList() : const [];
    } catch (_) {
      return const [];
    }
  }

  static Future<bool> hasSession() async =>
      (await accessToken()) != null || (await refreshToken()) != null;

  /// [persist] null: giữ chế độ của lần lưu trước (vd. khi làm mới token).
  static Future<void> save({
    String? accessToken,
    String? refreshToken,
    bool? persist,
  }) async {
    rolesCache = null;
    if (accessToken != null)
      await PersonalPreferences.instance.activateToken(accessToken);
    if (persist != null) _persist = persist;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (_persist) {
      _memoryAccess = null;
      _memoryRefresh = null;
      if (accessToken != null) await prefs.setString(_accessKey, accessToken);
      if (refreshToken != null)
        await prefs.setString(_refreshKey, refreshToken);
      return;
    }
    await prefs.remove(_accessKey);
    await prefs.remove(_refreshKey);
    if (accessToken != null) _memoryAccess = accessToken;
    if (refreshToken != null) _memoryRefresh = refreshToken;
  }

  static Future<void> clear() async {
    rolesCache = null;
    await PersonalPreferences.instance.activateToken(null);
    _memoryAccess = null;
    _memoryRefresh = null;
    _persist = true;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessKey);
    await prefs.remove(_refreshKey);
  }
}
