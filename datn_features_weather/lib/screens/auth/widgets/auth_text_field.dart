import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/auth_repositories.dart';

class AuthTextField extends StatefulWidget {
  final String fieldKey;
  final String label;
  final String hint;
  final String icon;
  final TextEditingController controller;
  final bool password;
  final bool compact;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const AuthTextField({
    super.key,
    required this.fieldKey,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.password = false,
    this.compact = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final String? error =
        context.select((AuthRepositories p) => p.fieldErrors[widget.fieldKey]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: OneUiText.authLabel),
        const SizedBox(height: 4),
        _buildBox(error != null),
        if (error != null) ...[
          const SizedBox(height: 4),
          Text(error, style: OneUiText.authFieldError),
        ],
      ],
    );
  }

  Widget _buildBox(bool hasError) {
    return Container(
      height: widget.compact ? 52 : 54,
      decoration: BoxDecoration(
        color: ColorApp.authFieldBg,
        borderRadius: BorderRadius.circular(widget.compact ? 14 : 16),
        border: Border.all(
            color: hasError ? ColorApp.authError : ColorApp.authBorder),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          AppSvgIcon(widget.icon, size: 18, color: ColorApp.authLabel),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              obscureText: widget.password && _obscure,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              onSubmitted: widget.onSubmitted,
              onChanged: (_) => context
                  .read<AuthRepositories>()
                  .clearFieldError(widget.fieldKey),
              style: widget.compact
                  ? OneUiText.authInputCompact
                  : OneUiText.authInput,
              cursorColor: ColorApp.authAccent,
              decoration: InputDecoration.collapsed(
                hintText: widget.hint,
                hintStyle: widget.compact
                    ? OneUiText.authHintCompact
                    : OneUiText.authHint,
              ),
            ),
          ),
          if (widget.password)
            GestureDetector(
              onTap: () => setState(() => _obscure = !_obscure),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: AppSvgIcon(
                  AppSvgs.eye,
                  size: 18,
                  color: _obscure ? ColorApp.authLabel : ColorApp.authAccent,
                ),
              ),
            )
          else
            const SizedBox(width: 16),
        ],
      ),
    );
  }
}
