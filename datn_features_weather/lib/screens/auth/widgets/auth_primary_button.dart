import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool compact;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: compact ? 52 : 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ColorApp.authAccent,
          borderRadius: BorderRadius.circular(compact ? 14 : 16),
          boxShadow: compact
              ? null
              : const [
                  BoxShadow(
                    color: ColorApp.authButtonShadow,
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
        ),
        child: Text(label, style: OneUiText.authButton),
      ),
    );
  }
}
