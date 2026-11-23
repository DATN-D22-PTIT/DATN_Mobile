import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../repository/auth_repositories.dart';

class AuthFormError extends StatelessWidget {
  const AuthFormError({super.key});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final String? error = context.select((AuthRepositories p) => p.formError);
    if (error == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(error,
          style: OneUiText.authFormError, textAlign: TextAlign.center),
    );
  }
}
