import 'package:datn_utilities/index.dart';

/// Một dòng nhật ký của GET /auth/me/audit-logs (AuditLogResponse của authen-service).
class AccountActivityModel {
  final String id;
  final String action;
  final String result;
  final String? errorCode;
  final String? targetName;
  final Map<String, dynamic>? before;
  final Map<String, dynamic>? after;
  final String? ipAddress;
  final String? userAgent;
  final DateTime? createdAt;

  const AccountActivityModel({
    required this.id,
    required this.action,
    required this.result,
    this.errorCode,
    this.targetName,
    this.before,
    this.after,
    this.ipAddress,
    this.userAgent,
    this.createdAt,
  });

  factory AccountActivityModel.fromJson(Map<String, dynamic> json) {
    return AccountActivityModel(
      id: json['id']?.toString() ?? '',
      action: json['action'] as String? ?? '',
      result: json['result'] as String? ?? 'SUCCESS',
      errorCode: json['errorCode'] as String?,
      targetName: json['targetName'] as String?,
      before: json['before'] is Map
          ? Map<String, dynamic>.from(json['before'] as Map)
          : null,
      after: json['after'] is Map
          ? Map<String, dynamic>.from(json['after'] as Map)
          : null,
      ipAddress: json['ipAddress'] as String?,
      userAgent: json['userAgent'] as String?,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toLocal(),
    );
  }

  bool get failed => result == 'FAILURE';

  String get actionLabel => LocaleKeys.auditActions[action] ?? action;

  /// Lý do thất bại bằng tiếng Việt (null khi thành công).
  String? get failureReason => failed
      ? (LocaleKeys.auditErrors[errorCode] ?? LocaleKeys.accountFailureUnknown)
      : null;

  String get resultLabel => failed
      ? LocaleKeys.accountResultFailure
      : LocaleKeys.accountResultSuccess;

  /// Các trường khác nhau giữa before / after (giống `auditChanges` của web).
  List<AccountActivityChange> get changes {
    final Map<String, dynamic> b = before ?? {};
    final Map<String, dynamic> a = after ?? {};
    final List<String> keys = [
      ...b.keys,
      ...a.keys.where((k) => !b.containsKey(k))
    ];
    return [
      for (final String k in keys)
        if (_text(k, b[k]) != _text(k, a[k]))
          AccountActivityChange(
            field: LocaleKeys.auditFields[k] ?? k,
            before: b.containsKey(k) ? _text(k, b[k]) : null,
            after: a.containsKey(k) ? _text(k, a[k]) : null,
            changed: before != null && b.containsKey(k) && a.containsKey(k),
          ),
    ];
  }

  /// Dòng mô tả ngắn trong danh sách: lý do thất bại, thay đổi đầu tiên, cách
  /// đăng nhập kèm thiết bị...
  String get summary {
    final List<String> parts = [];
    if (failed) {
      final String? method = _text('method', after?['method']);
      if (method != null) parts.add(method);
      parts.add(failureReason!);
      return parts.join(' · ');
    }
    switch (action) {
      case 'LOGIN':
      case 'REGISTER':
        final String? method = after?['method'] as String?;
        if (method != null)
          parts.add(LocaleKeys.auditLoginMethods[method] ?? method);
        final String? device = deviceLabel;
        if (device != null) parts.add(device);
        return parts.join(' · ');
      case 'PASSWORD_CHANGE':
        return after?['firstPassword'] == true
            ? LocaleKeys.accountFirstPassword
            : LocaleKeys.accountAllDevicesLoggedOut;
      case 'LOGOUT':
        return deviceLabel ?? '';
      default:
        final List<AccountActivityChange> list = changes;
        if (list.isEmpty) return deviceLabel ?? '';
        final AccountActivityChange c = list.first;
        return c.changed
            ? '${c.field}: ${c.before ?? '-'} → ${c.after ?? '-'}'
            : '${c.field}: ${c.after ?? c.before ?? '-'}';
    }
  }

  /// "Chrome · Windows", "Ứng dụng di động"... (giống `describeUserAgent` của web);
  /// không nhận ra (curl, công cụ test...) -> "Thiết bị khác", không hiện chuỗi kỹ thuật.
  String? get deviceLabel => describeUserAgent(userAgent);

  static String? describeUserAgent(String? ua) {
    if (ua == null || ua.isEmpty) return null;
    if (ua.startsWith('Dart/')) return LocaleKeys.accountDeviceMobile;
    String? browser;
    for (final MapEntry<String, RegExp> e in _browsers.entries) {
      if (e.value.hasMatch(ua)) {
        browser = e.key;
        break;
      }
    }
    String? system;
    for (final MapEntry<String, RegExp> e in _systems.entries) {
      if (e.value.hasMatch(ua)) {
        system = e.key;
        break;
      }
    }
    final String text = [browser, system].whereType<String>().join(' · ');
    return text.isEmpty ? LocaleKeys.accountDeviceOther : text;
  }

  // Thứ tự quan trọng: mẫu cụ thể đứng trước (Edge, Opera chứa "Chrome"...).
  static Map<String, RegExp> get _browsers => {
        'Edge': RegExp(r'Edg(e|A|iOS)?/'),
        'Opera': RegExp(r'OPR/|Opera'),
        'Cốc Cốc': RegExp(r'coc_coc_browser', caseSensitive: false),
        'Samsung Internet': RegExp(r'SamsungBrowser/'),
        'Firefox': RegExp(r'Firefox/|FxiOS/'),
        'Chrome': RegExp(r'Chrome/|CriOS/'),
        'Safari': RegExp(r'Safari/'),
      };

  static Map<String, RegExp> get _systems => {
        'Windows': RegExp(r'Windows'),
        'Android': RegExp(r'Android'),
        'iOS': RegExp(r'iPhone|iPad|iPod'),
        'macOS': RegExp(r'Mac OS X|Macintosh'),
        'Linux': RegExp(r'Linux|X11'),
      };

  /// Giá trị before / after dạng chữ: mã đã biết dịch sang tiếng Việt, đúng / sai
  /// thành Có / Không, mảng nối bằng dấu phẩy.
  static String? _text(String field, dynamic value) {
    if (value == null || value == '') return null;
    if (value is List)
      return value.map((v) => _text(field, v) ?? '-').join(', ');
    if (value is bool)
      return value ? LocaleKeys.accountYes : LocaleKeys.accountNo;
    final String s = value.toString();
    return switch (field) {
      'method' => LocaleKeys.auditLoginMethods[s] ?? s,
      'status' => LocaleKeys.auditUserStatus[s] ?? s,
      'roles' => LocaleKeys.auditRoles[s] ?? s,
      _ => s,
    };
  }
}

class AccountActivityChange {
  final String field;
  final String? before;
  final String? after;

  /// true: có cả trước và sau (đổi giá trị); false: thông tin kèm theo.
  final bool changed;

  const AccountActivityChange({
    required this.field,
    required this.before,
    required this.after,
    required this.changed,
  });
}

/// Một trang của GET /auth/me/audit-logs: `{ items, page, size, total }`.
class AccountActivityPageModel {
  final List<AccountActivityModel> items;
  final int page;
  final int total;

  const AccountActivityPageModel({
    required this.items,
    required this.page,
    required this.total,
  });

  factory AccountActivityPageModel.fromJson(Map<String, dynamic> json) {
    final dynamic list = json['items'];
    return AccountActivityPageModel(
      items: list is List
          ? [
              for (final dynamic e in list)
                if (e is Map<String, dynamic>) AccountActivityModel.fromJson(e),
            ]
          : [],
      page: (json['page'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}
