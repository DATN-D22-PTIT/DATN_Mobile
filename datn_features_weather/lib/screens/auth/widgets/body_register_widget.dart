import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/auth_repositories.dart';
import 'auth_background.dart';
import 'auth_form_error.dart';
import 'auth_link_row.dart';
import 'auth_primary_button.dart';
import 'auth_terms_field.dart';
import 'auth_text_field.dart';

class BodyRegisterWidget extends StatefulWidget {
  const BodyRegisterWidget({super.key});

  @override
  State<BodyRegisterWidget> createState() => _BodyRegisterWidgetState();
}

class _BodyRegisterWidgetState extends State<BodyRegisterWidget> {
  final TextEditingController _fullName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _acceptTerms = true;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return SelectorBase<AuthRepositories>(
      selector: (ctx, p) => p.statusRegister,
      contextParrent: context,
      onRepositorySuccess: (repo) => _buildContent(),
      onRepositoryError: (repo) => _buildContent(),
      onRepository: (repo) => _buildContent(),
    );
  }

  Widget _buildContent() {
    return AuthBackground(
      decorLeft: 240,
      showSideDecor: false,
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                Expanded(child: _buildCard()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.paddingOf(context).top + 11, 24, 29),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(false),
            child: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: ColorApp.authGlass,
              ),
              child: const AppSvgIcon(AppSvgs.chevronLeft,
                  size: 22, color: ColorApp.white),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.authRegisterTitle,
                    style: OneUiText.authRegisterTitle),
                const SizedBox(height: 5),
                Text(LocaleKeys.authRegisterSubtitle,
                    style: OneUiText.authRegisterSubtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: const BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            fieldKey: AuthRepositories.fieldFullName,
            label: LocaleKeys.authFullName,
            hint: LocaleKeys.authFullNameHint,
            icon: AppSvgs.user,
            controller: _fullName,
            compact: true,
            keyboardType: TextInputType.name,
          ),
          const SizedBox(height: 14),
          AuthTextField(
            fieldKey: AuthRepositories.fieldEmail,
            label: LocaleKeys.authEmail,
            hint: LocaleKeys.authEmailHint,
            icon: AppSvgs.mail,
            controller: _email,
            compact: true,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          AuthTextField(
            fieldKey: AuthRepositories.fieldPassword,
            label: LocaleKeys.authPassword,
            hint: LocaleKeys.authPasswordHint,
            icon: AppSvgs.lock,
            controller: _password,
            password: true,
            compact: true,
          ),
          const SizedBox(height: 14),
          AuthTextField(
            fieldKey: AuthRepositories.fieldConfirmPassword,
            label: LocaleKeys.authConfirmPassword,
            hint: LocaleKeys.authPasswordHint,
            icon: AppSvgs.lock,
            controller: _confirm,
            password: true,
            compact: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 18),
          AuthTermsField(
            value: _acceptTerms,
            onChanged: (v) => setState(() => _acceptTerms = v),
          ),
          const SizedBox(height: 22),
          const AuthFormError(),
          AuthPrimaryButton(
            label: LocaleKeys.authRegisterButton,
            onTap: _submit,
            compact: true,
          ),
          const SizedBox(height: 24),
          AuthLinkRow(
            text: LocaleKeys.authHaveAccount,
            link: LocaleKeys.authLoginLink,
            linkStyle: OneUiText.authLinkBold,
            onTap: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final bool ok = await context.read<AuthRepositories>().register(
          fullName: _fullName.text,
          email: _email.text,
          password: _password.text,
          confirmPassword: _confirm.text,
          acceptTerms: _acceptTerms,
        );
    if (!mounted || !ok) return;
    Navigator.of(context).pop(true);
  }
}
