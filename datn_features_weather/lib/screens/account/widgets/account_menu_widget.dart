import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import 'item_account_menu.dart';

class AccountMenuWidget extends StatelessWidget {
  final List<AccountMenuEntry> items;

  const AccountMenuWidget({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ColorApp.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorApp.accountBorder),
      ),
      child: Material(
        color: ColorApp.white,
        child: Column(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(
                      height: 1, thickness: 1, color: ColorApp.accountBorder),
                ),
              ItemAccountMenu(entry: items[i]),
            ],
          ],
        ),
      ),
    );
  }
}
