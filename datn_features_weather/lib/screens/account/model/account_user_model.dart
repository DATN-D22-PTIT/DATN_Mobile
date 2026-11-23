import 'package:datn_utilities/index.dart';

class AccountUserModel {
  final String id;
  final String fullName;
  final String? email;
  final String? phone;
  final String? organization;
  final String? avatarUrl;
  final bool emailVerified;
  final bool phoneVerified;

  /// false: tài khoản tạo qua Google / OTP, chưa có mật khẩu (Đổi mật khẩu -> Đặt mật khẩu).
  final bool hasPassword;

  final List<String> roles;

  final String? status;
  final List<String> linkedProviders;
  final DateTime? createdAt;

  const AccountUserModel({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    this.organization,
    this.avatarUrl,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.hasPassword = true,
    this.roles = const [],
    this.status,
    this.linkedProviders = const [],
    this.createdAt,
  });

  factory AccountUserModel.fromJson(Map<String, dynamic> json) {
    return AccountUserModel(
      id: json['id']?.toString() ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      organization: json['organization'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      emailVerified: json['emailVerified'] as bool? ?? false,
      phoneVerified: json['phoneVerified'] as bool? ?? false,
      hasPassword: json['hasPassword'] as bool? ?? true,
      roles: _strings(json['roles'], key: 'role'),
      status: json['status'] as String?,
      linkedProviders: _strings(json['linkedProviders'] ?? json['providers']),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }

  static List<String> _strings(dynamic value, {String? key}) {
    if (value is! List) return [];
    return [
      for (final dynamic e in value)
        if (e is String)
          e
        else if (key != null && e is Map && e[key] is String)
          e[key] as String,
    ];
  }

  static List<String> _rolePriority = ['ADMIN', 'RESEARCHER', 'USER'];

  String get primaryRole =>
      _rolePriority.firstWhere(roles.contains, orElse: () => 'USER');

  String get roleLabel => switch (primaryRole) {
        'ADMIN' => LocaleKeys.accountRoleAdmin,
        'RESEARCHER' => LocaleKeys.accountRoleResearcher,
        _ => LocaleKeys.accountRoleUser,
      };

  String get roleShortLabel => switch (primaryRole) {
        'ADMIN' => LocaleKeys.accountRoleAdminShort,
        'RESEARCHER' => LocaleKeys.accountRoleResearcherShort,
        _ => LocaleKeys.accountRoleUser,
      };

  String get statusLabel => status == 'LOCKED'
      ? LocaleKeys.accountStatusLocked
      : LocaleKeys.accountStatusActive;

  String get contact {
    if (email != null && email!.isNotEmpty) return email!;
    if (phone != null && phone!.isNotEmpty) return phone!;
    return LocaleKeys.accountNoEmail;
  }

  String get initials => initialsOf(fullName);

  static String initialsOf(String name) {
    final List<String> words =
        name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return (words.first.substring(0, 1) + words.last.substring(0, 1))
        .toUpperCase();
  }
}
