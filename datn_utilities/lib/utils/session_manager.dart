import 'package:flutter/material.dart';

import 'google_auth.dart';
import 'token_storage.dart';

/// Kết thúc phiên đăng nhập cho toàn app (hết hạn / đăng xuất).
///
/// Không giữ `BuildContext`: app gắn [navigatorKey] / [messengerKey] vào
/// `MaterialApp` và đăng ký [onSessionEnded] để đưa về màn Đăng nhập.
class SessionManager {
  SessionManager._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// App đăng ký: điều hướng về Đăng nhập; [expired] = true khi phiên hết hạn.
  static void Function(bool expired)? onSessionEnded;

  /// Phiên hết hạn (refresh thất bại / 401).
  static Future<void> expire() => end(expired: true);

  /// Xoá token và báo app về Đăng nhập. Gọi nhiều lần (nhiều request cùng lỗi)
  /// chỉ điều hướng một lần.
  static Future<void> end({required bool expired}) async {
    final bool hadSession = await TokenStorage.hasSession();
    await TokenStorage.clear();
    await GoogleAuth.signOut();
    if (!hadSession) return;
    onSessionEnded?.call(expired);
  }
}
