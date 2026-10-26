import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../../weather/weather_screen.dart';
import '../register_screen.dart';
import '../repository/auth_repositories.dart';
import 'auth_background.dart';
import 'auth_checkbox.dart';
import 'auth_form_error.dart';
import 'auth_link_row.dart';
import 'auth_primary_button.dart';
import 'auth_text_field.dart';

class BodyLoginWidget extends StatefulWidget {
  const BodyLoginWidget({super.key});

  @override
  State<BodyLoginWidget> createState() => _BodyLoginWidgetState();
}

class _BodyLoginWidgetState extends State<BodyLoginWidget> {
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _remember = true;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SelectorBase<AuthRepositories>(
      selector: (ctx, p) => p.statusLogin,
      contextParrent: context,
      onRepositorySuccess: (repo) => _buildContent(),
      onRepositoryError: (repo) => _buildContent(),
      onRepository: (repo) => _buildContent(),
    );
  }

  Widget _buildContent() {
    return AuthBackground(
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
      padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 25, 24, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: ColorApp.authGlass,
                ),
                child: const AppSvgIcon(AppSvgs.cloud, size: 24, color: ColorApp.white),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(LocaleKeys.authBrand, style: OneUiText.authBrand),
                  SizedBox(height: 4),
                  Text(LocaleKeys.authBrandSub, style: OneUiText.authBrandSub),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(LocaleKeys.authLoginTitle, style: OneUiText.authTitle),
          const SizedBox(height: 4),
          const Text(LocaleKeys.authLoginSubtitle, style: OneUiText.authSubtitle),
        ],
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
      decoration: const BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            fieldKey: AuthRepositories.fieldIdentifier,
            label: LocaleKeys.authEmail,
            hint: LocaleKeys.authEmailHint,
            icon: AppSvgs.mail,
            controller: _identifier,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            fieldKey: AuthRepositories.fieldPassword,
            label: LocaleKeys.authPassword,
            hint: LocaleKeys.authPasswordHint,
            icon: AppSvgs.lock,
            controller: _password,
            password: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 14),
          _buildOptionsRow(),
          const SizedBox(height: 12),
          const AuthFormError(),
          AuthPrimaryButton(label: LocaleKeys.authLoginButton, onTap: _submit),
          const SizedBox(height: 28),
          _buildDivider(),
          const SizedBox(height: 25),
          _buildGoogleButton(),
          const SizedBox(height: 28),
          AuthLinkRow(
            text: LocaleKeys.authNoAccount,
            link: LocaleKeys.authRegisterNow,
            onTap: _openRegister,
          ),
          const SizedBox(height: 13),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 23),
            child: Text(
              LocaleKeys.authTerms,
              style: OneUiText.authTerms,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppSvgIcon(AppSvgs.lock, size: 14, color: ColorApp.authHint),
              SizedBox(width: 6),
              Text(LocaleKeys.authSecurity, style: OneUiText.authSecurity),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsRow() {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: AuthCheckbox(
              value: _remember,
              label: LocaleKeys.authRemember,
              onChanged: (v) => setState(() => _remember = v),
            ),
          ),
        ),
        GestureDetector(
          onTap: () => _showMessage(LocaleKeys.authForgotSoon),
          child: const Text(LocaleKeys.authForgot, style: OneUiText.authLink),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return const Row(
      children: [
        Expanded(child: Divider(height: 1, thickness: 1, color: ColorApp.authBorder)),
        SizedBox(width: 10),
        Text(LocaleKeys.authOrContinue, style: OneUiText.authDivider),
        SizedBox(width: 10),
        Expanded(child: Divider(height: 1, thickness: 1, color: ColorApp.authBorder)),
      ],
    );
  }

  Widget _buildGoogleButton() {
    return GestureDetector(
      onTap: _submitGoogle,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: ColorApp.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorApp.authBorder),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppSvgIcon(AppSvgs.google, size: 20),
            SizedBox(width: 10),
            Text(LocaleKeys.authGoogle, style: OneUiText.authGoogle),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final bool ok = await context.read<AuthRepositories>().login(
          identifier: _identifier.text,
          password: _password.text,
          remember: _remember,
        );
    if (!mounted || !ok) return;
    _openForecast();
  }

  Future<void> _submitGoogle() async {
    FocusScope.of(context).unfocus();
    final bool ok = await context
        .read<AuthRepositories>()
        .loginWithGoogle(remember: _remember);
    if (!mounted || !ok) return;
    _openForecast();
  }

  Future<void> _openRegister() async {
    final bool? registered = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
    if (!mounted || registered != true) return;
    _openForecast();
  }

  void _openForecast() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WeatherScreen()),
      (_) => false,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: OneUiText.toast)),
    );
  }
}
