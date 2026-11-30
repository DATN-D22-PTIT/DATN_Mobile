import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/auth_repositories.dart';
import 'auth_checkbox.dart';

class AuthTermsField extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const AuthTermsField(
      {super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final String? error = context.select(
      (AuthRepositories p) => p.fieldErrors[AuthRepositories.fieldAcceptTerms],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthCheckbox(
          value: value,
          label: LocaleKeys.authAcceptTerms,
          onChanged: (v) {
            onChanged(v);
            context
                .read<AuthRepositories>()
                .clearFieldError(AuthRepositories.fieldAcceptTerms);
          },
        ),
        if (error != null) ...[
          const SizedBox(height: 4),
          Text(error, style: OneUiText.authFieldError),
        ],
      ],
    );
  }
}
