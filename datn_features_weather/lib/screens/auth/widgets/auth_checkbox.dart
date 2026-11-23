import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class AuthCheckbox extends StatelessWidget {
  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  const AuthCheckbox({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: value ? ColorApp.authAccent : ColorApp.white,
              borderRadius: BorderRadius.circular(6),
              border: value
                  ? null
                  : Border.all(color: ColorApp.authBorder, width: 1.5),
            ),
            child: value
                ? const AppSvgIcon(AppSvgs.check,
                    size: 14, color: ColorApp.white)
                : null,
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(label, style: OneUiText.authCheckLabel)),
        ],
      ),
    );
  }
}
