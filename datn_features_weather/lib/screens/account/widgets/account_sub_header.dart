import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class AccountSubHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AccountSubHeader(
      {super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppScreenHeader(
          title: title,
          subtitle: subtitle,
          onBack: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
