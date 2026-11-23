import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Nút chữ trong bảng bản đồ: [primary] = nền xanh, ngược lại = viền xám nền trắng.
/// [onTap] null = bị khoá.
class MapActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool primary;
  final VoidCallback? onTap;

  const MapActionButton({
    super.key,
    required this.label,
    this.icon,
    this.primary = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final bool enabled = onTap != null;
    final Color background = primary
        ? (enabled ? ColorApp.mapAccent : ColorApp.mapSimDisabled)
        : ColorApp.white;
    final TextStyle style =
        primary ? OneUiText.mapButtonPrimary : OneUiText.mapButtonSecondary;
    final BorderRadius radius = BorderRadius.circular(14);
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: primary
            ? BorderSide.none
            : const BorderSide(color: ColorApp.mapDivider),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: style.color),
                const SizedBox(width: 6),
              ],
              Text(label, style: style),
            ],
          ),
        ),
      ),
    );
  }
}
