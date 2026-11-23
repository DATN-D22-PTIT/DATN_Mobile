import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class AccountStatCard extends StatelessWidget {
  final String label;
  final String value;

  const AccountStatCard({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ColorApp.accountBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: OneUiText.accountStatLabel),
          const SizedBox(height: 8),
          Text(
            value,
            style: OneUiText.accountStatValue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
