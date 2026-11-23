import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class AuthLinkRow extends StatelessWidget {
  final String text;
  final String link;
  final TextStyle linkStyle;
  final VoidCallback onTap;

  const AuthLinkRow({
    super.key,
    required this.text,
    required this.link,
    required this.onTap,
    this.linkStyle = OneUiText.authLink,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: OneUiText.authMuted),
        const SizedBox(width: 5),
        GestureDetector(onTap: onTap, child: Text(link, style: linkStyle)),
      ],
    );
  }
}
