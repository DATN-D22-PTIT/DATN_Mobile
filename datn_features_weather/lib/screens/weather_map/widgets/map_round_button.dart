import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

class MapRoundButton extends StatelessWidget {
  final IconData icon;
  final Widget? iconWidget;
  final Color iconColor;
  final VoidCallback? onTap;
  final bool glass;
  final bool busy;
  final double iconSize;

  const MapRoundButton({
    super.key,
    required this.icon,
    this.iconWidget,
    required this.iconColor,
    this.onTap,
    this.glass = false,
    this.busy = false,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: busy ? null : onTap,
        customBorder: const CircleBorder(),
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: glass ? ColorApp.mapGlass : ColorApp.mapButton,
            border: glass ? Border.all(color: ColorApp.mapGlassBorder) : null,
            boxShadow: glass
                ? null
                : const [
                    BoxShadow(
                      color: ColorApp.mapShadow,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
          ),
          child: Center(
            child: busy
                ? SizedBox(
                    width: iconSize - 2,
                    height: iconSize - 2,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: iconColor,
                    ),
                  )
                : iconWidget ?? Icon(icon, size: iconSize, color: iconColor),
          ),
        ),
      ),
    );
  }
}
