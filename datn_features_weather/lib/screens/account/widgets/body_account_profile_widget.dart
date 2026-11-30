import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/account_user_model.dart';
import '../repository/account_profile_repositories.dart';
import 'account_form_parts.dart';
import 'account_input_field.dart';
import 'account_sub_header.dart';

class BodyAccountProfileWidget extends StatefulWidget {
  const BodyAccountProfileWidget({super.key});

  @override
  State<BodyAccountProfileWidget> createState() =>
      _BodyAccountProfileWidgetState();
}

class _BodyAccountProfileWidgetState extends State<BodyAccountProfileWidget> {
  late final TextEditingController _fullName;
  late final TextEditingController _phone;
  late final TextEditingController _organization;
  late AccountUserModel _initial;

  @override
  void initState() {
    super.initState();
    _initial = context.read<AccountProfileRepositories>().user;
    _fullName = TextEditingController(text: _initial.fullName);
    _phone = TextEditingController(text: _initial.phone ?? '');
    _organization = TextEditingController(text: _initial.organization ?? '');
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _organization.dispose();
    super.dispose();
  }

  /// Có thay đổi so với hồ sơ đang lưu (nút Lưu chỉ bật khi có thay đổi, giống web).
  bool get _dirty =>
      _fullName.text != _initial.fullName ||
      _phone.text != (_initial.phone ?? '') ||
      _organization.text != (_initial.organization ?? '');

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SelectorBase<AccountProfileRepositories>(
      selector: (ctx, p) => p.statusSave,
      contextParrent: context,
      onRepositorySuccess: (repo) => _buildContent(),
      onRepositoryError: (repo) => _buildContent(),
      onRepository: (repo) => _buildContent(),
    );
  }

  Widget _buildContent() {
    final AccountProfileRepositories repo =
        context.watch<AccountProfileRepositories>();
    final AccountUserModel user = repo.user;
    return SafeArea(
      top: false,
      child: Column(
        children: [
          AccountSubHeader(
            title: LocaleKeys.accountProfileTitle,
            subtitle: LocaleKeys.accountProfileSubtitle,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
              children: [
                _buildSummary(user),
                const SizedBox(height: 20),
                AccountSectionLabel(
                  icon: AppSvgs.user,
                  text: LocaleKeys.accountSectionProfile,
                ),
                const SizedBox(height: 10),
                AccountInputField(
                  label: LocaleKeys.accountFullName,
                  icon: AppSvgs.user,
                  hint: LocaleKeys.accountFullNameHint,
                  controller: _fullName,
                  error: repo
                      .fieldErrors[AccountProfileRepositories.fieldFullName],
                  onChanged: (_) =>
                      _changed(AccountProfileRepositories.fieldFullName),
                ),
                const SizedBox(height: 14),
                AccountInputField(
                  label: LocaleKeys.accountEmail,
                  icon: AppSvgs.mail,
                  readOnlyText: user.email ?? LocaleKeys.accountNoEmail,
                ),
                const SizedBox(height: 14),
                AccountInputField(
                  label: LocaleKeys.accountPhone,
                  icon: AppSvgs.phone,
                  hint: LocaleKeys.accountPhoneHint,
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  error:
                      repo.fieldErrors[AccountProfileRepositories.fieldPhone],
                  onChanged: (_) =>
                      _changed(AccountProfileRepositories.fieldPhone),
                ),
                const SizedBox(height: 14),
                AccountInputField(
                  label: LocaleKeys.accountOrganization,
                  icon: AppSvgs.briefcase,
                  hint: LocaleKeys.accountOrganizationHint,
                  controller: _organization,
                  textInputAction: TextInputAction.done,
                  error: repo.fieldErrors[
                      AccountProfileRepositories.fieldOrganization],
                  onChanged: (_) =>
                      _changed(AccountProfileRepositories.fieldOrganization),
                ),
                const SizedBox(height: 22),
                AccountSectionLabel(
                  icon: AppSvgs.shield,
                  text: LocaleKeys.accountSectionRoles,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final String r in _roleLabels(user)) _buildRoleChip(r)
                  ],
                ),
                const SizedBox(height: 8),
                Text(LocaleKeys.accountRolesHint,
                    style: OneUiText.accountHelper),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              children: [
                AccountFormError(message: repo.formError),
                AccountPrimaryButton(
                  label: LocaleKeys.accountSave,
                  icon: AppSvgs.checkCircle,
                  onTap: _dirty ? _save : null,
                ),
                AccountBottomLine(
                  child: TextButton(
                    onPressed: _dirty ? _reset : null,
                    child: Text(
                      LocaleKeys.accountCancelChanges,
                      style: OneUiText.accountTextButton,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(AccountUserModel user) {
    final DateTime? joined = user.createdAt?.toLocal();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorApp.accountBorder),
      ),
      child: Row(
        children: [
          _buildAvatar(user),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: OneUiText.accountSummaryName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (joined != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    '${LocaleKeys.accountJoinedPrefix}${_date(joined)}',
                    style: OneUiText.accountSummaryMeta,
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final String p in user.linkedProviders)
                      _buildProviderPill(p),
                    _buildPill(
                      user.statusLabel,
                      OneUiText.accountPillSuccess,
                      ColorApp.accountSuccessBg,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(AccountUserModel user) {
    final Widget initials = Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: ColorApp.accountAccent,
        shape: BoxShape.circle,
      ),
      child: Text(user.initials, style: OneUiText.accountSummaryInitials),
    );
    final String? url = user.avatarUrl;
    if (url == null || url.isEmpty) return initials;
    return ClipOval(
      child: AppNetworkImage(
          url: url, width: 48, height: 48, placeholder: initials),
    );
  }

  Widget _buildProviderPill(String provider) {
    final String label = LocaleKeys.auditLoginMethods[provider] ?? provider;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ColorApp.accountPopupIconBg,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppSvgIcon(AppSvgs.link, size: 11, color: ColorApp.accountAccent),
          const SizedBox(width: 4),
          Text(label, style: OneUiText.accountPillAccent),
        ],
      ),
    );
  }

  Widget _buildPill(String text, TextStyle style, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Text(text, style: style),
    );
  }

  Widget _buildRoleChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: ColorApp.accountFieldDisabledBg,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Text(label, style: OneUiText.accountRoleChip),
    );
  }

  List<String> _roleLabels(AccountUserModel user) {
    final List<String> roles = user.roles.isEmpty ? ['USER'] : user.roles;
    return [for (final String r in roles) LocaleKeys.auditRoles[r] ?? r];
  }

  void _changed(String field) {
    context.read<AccountProfileRepositories>().clearFieldError(field);
    setState(() {});
  }

  void _reset() {
    FocusScope.of(context).unfocus();
    setState(() {
      _fullName.text = _initial.fullName;
      _phone.text = _initial.phone ?? '';
      _organization.text = _initial.organization ?? '';
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final AccountProfileRepositories repo =
        context.read<AccountProfileRepositories>();
    final bool ok = await repo.save(
      fullName: _fullName.text,
      phone: _phone.text,
      organization: _organization.text,
    );
    if (!mounted || !ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(LocaleKeys.accountProfileSaved, style: OneUiText.toast),
      ),
    );
    Navigator.of(context).pop(repo.user);
  }

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}
