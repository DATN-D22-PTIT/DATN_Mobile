import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Ô chỉ số trong bảng chi tiết. Khi mô phỏng: có [onTap] = sửa được (hiện bút
/// chì), có [delta] = đã đổi (viền teal, nhãn chênh lệch và giá trị gốc).
class ItemMapMetric extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final String? delta;
  final String? baseValue;

  const ItemMapMetric({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.onTap,
    this.delta,
    this.baseValue,
  });

  static const BorderRadius _radius = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final bool edited = delta != null;
    return Material(
      color: edited ? ColorApp.mapSimEditedBg : ColorApp.mapTile,
      shape: RoundedRectangleBorder(
        borderRadius: _radius,
        side: edited
            ? const BorderSide(color: ColorApp.mapAccent, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: _radius,
        child: SizedBox(
          height: 46,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(icon, size: 16, color: iconColor),
                const SizedBox(width: 6),
                Expanded(child: edited ? _buildEdited() : _buildText()),
                if (!edited && onTap != null)
                  const Icon(Icons.edit_outlined,
                      size: 14, color: ColorApp.mapTextMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildText() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: OneUiText.mapTileLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Text(value,
            style: OneUiText.mapTileValue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _buildEdited() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label,
                  style: OneUiText.mapTileLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: const BoxDecoration(
                color: ColorApp.mapAccent,
                borderRadius: BorderRadius.all(Radius.circular(9)),
              ),
              child: Text(delta!, style: OneUiText.mapSimBadge),
            ),
          ],
        ),
        const SizedBox(height: 2),
        LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.7),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value, style: OneUiText.mapTileValue),
                ),
              ),
              const SizedBox(width: 4),
              if (baseValue != null)
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text('${LocaleKeys.mapSimulationBase} $baseValue',
                        style: OneUiText.mapSimBase),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
