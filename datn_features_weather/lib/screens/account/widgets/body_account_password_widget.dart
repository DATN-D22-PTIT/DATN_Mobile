import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/account_password_repositories.dart';
import 'account_form_parts.dart';
import 'account_input_field.dart';
import 'account_sub_header.dart';

class BodyAccountPasswordWidget extends StatefulWidget {
  const BodyAccountPasswordWidget({super.key});

  @override
  State<BodyAccountPasswordWidget> createState() =>
      _BodyAccountPasswordWidgetState();
}

class _BodyAccountPasswordWidgetState extends State<BodyAccountPasswordWidget> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SelectorBase<AccountPasswordRepositories>(
      selector: (ctx, p) => p.statusSave,
      contextParrent: context,
      onRepositorySuccess: (repo) => _buildContent(),
      onRepositoryError: (repo) => _buildContent(),
      onRepository: (repo) => _buildContent(),
    );
  }

  Widget _buildContent() {
    final AccountPasswordRepositories repo =
        context.watch<AccountPasswordRepositories>();
    final bool firstTime = repo.firstTime;
    final bool canSubmit =
        repo.canSubmit(_current.text, _password.text, _confirm.text);
    return SafeArea(
      top: false,
      child: Column(
        children: [
          AccountSubHeader(
            title: firstTime
                ? LocaleKeys.accountPasswordSetTitle
                : LocaleKeys.accountPasswordTitle,
            subtitle: LocaleKeys.accountPasswordSubtitle,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
              children: [
                if (firstTime) ...[
                  AccountNoteBox(
                      text: LocaleKeys.accountPasswordFirstTime, accent: true),
                  const SizedBox(height: 16),
                ] else ...[
                  AccountInputField(
                    label: LocaleKeys.accountPasswordCurrent,
                    icon: AppSvgs.lock,
                    hint: LocaleKeys.accountPasswordCurrentHint,
                    controller: _current,
                    password: true,
                    onChanged: _changed,
                  ),
                  const SizedBox(height: 14),
                ],
                AccountInputField(
                  label: LocaleKeys.accountPasswordNew,
                  icon: AppSvgs.key,
                  hint: LocaleKeys.accountPasswordNewHint,
                  controller: _password,
                  password: true,
                  onChanged: _changed,
                ),
                const SizedBox(height: 14),
                AccountInputField(
                  label: LocaleKeys.accountPasswordConfirm,
                  icon: AppSvgs.key,
                  hint: LocaleKeys.accountPasswordConfirmHint,
                  controller: _confirm,
                  password: true,
                  textInputAction: TextInputAction.done,
                  onChanged: _changed,
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 18),
                _buildRules(),
                if (!firstTime) ...[
                  const SizedBox(height: 16),
                  AccountNoteBox(text: LocaleKeys.accountPasswordNote),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              children: [
                AccountFormError(message: repo.formError),
                AccountPrimaryButton(
                  label: firstTime
                      ? LocaleKeys.accountPasswordSetButton
                      : LocaleKeys.accountPasswordUpdate,
                  icon: AppSvgs.lock,
                  onTap: canSubmit ? _submit : null,
                ),
                AccountBottomLine(
                  child: canSubmit
                      ? null
                      : Text(
                          LocaleKeys.accountPasswordButtonHint,
                          style: OneUiText.accountHelper,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRules() {
    final List<PasswordRule> rules =
        AccountPasswordRepositories.rules(_password.text, _confirm.text);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorApp.accountBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AccountSectionLabel(
              icon: AppSvgs.shield, text: LocaleKeys.accountPasswordRules),
          const SizedBox(height: 10),
          for (final PasswordRule r in rules)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  AppSvgIcon(
                    r.ok ? AppSvgs.checkCircle : AppSvgs.circle,
                    size: 16,
                    color:
                        r.ok ? ColorApp.accountSuccess : ColorApp.accountHint,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    r.label,
                    style: r.ok
                        ? OneUiText.accountRuleOk
                        : OneUiText.accountRuleTodo,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _changed(String _) {
    context.read<AccountPasswordRepositories>().clearError();
    setState(() {});
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final AccountPasswordRepositories repo =
        context.read<AccountPasswordRepositories>();
    final bool ok = await repo.submit(
      current: _current.text,
      password: _password.text,
      confirm: _confirm.text,
    );
    if (!mounted || !ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          repo.firstTime
              ? LocaleKeys.accountPasswordSetDone
              : LocaleKeys.accountPasswordChanged,
          style: OneUiText.toast,
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }
}
