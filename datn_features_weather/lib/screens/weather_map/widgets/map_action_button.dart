import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Nút cao 48 ở cuối bảng chi tiết (Figma "Mô phỏng", "Hủy", "Bắt đầu"):
/// [primary] nền teal chữ trắng, ngược lại nền nhạt viền. [onTap] null = khoá.
class MapActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool primary;
  final bool busy;
  final VoidCallback? onTap;

  const MapActionButton({
    super.key,
    required this.label,
    this.icon,
    this.primary = true,
    this.busy = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null && !busy;
    final Color fg = primary ? ColorApp.white : ColorApp.mapTextPrimary;
    final Color bg = primary
        ? (enabled || busy ? ColorApp.mapAccent : ColorApp.mapSimDisabled)
        : ColorApp.white;
    final TextStyle style =
        primary ? OneUiText.mapButtonPrimary : OneUiText.mapButtonSecondary;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          side: primary
              ? BorderSide.none
              : const BorderSide(color: ColorApp.mapDivider),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: SizedBox(
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (busy)
                  SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  )
                else if (icon != null)
                  Icon(icon, size: 20, color: fg),
                if (busy || icon != null) const SizedBox(width: 8),
                Flexible(
                  child: Text(label,
                      style: style,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
