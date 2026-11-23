import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Ô chỉ số trong bảng chi tiết. Khi mô phỏng: có [onTap] = sửa được (hiện bút chì),
/// có [delta] = đã sửa (viền xanh, nhãn chênh lệch và giá trị gốc).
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

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final bool edited = delta != null;
    final BorderRadius radius = BorderRadius.circular(12);
    return Material(
      color: edited ? ColorApp.mapSimEditedBg : ColorApp.mapTile,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: edited
            ? BorderSide(color: ColorApp.mapAccent, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          height: 46,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(icon, size: 16, color: iconColor),
                SizedBox(width: 6),
                Expanded(child: _buildText()),
                if (edited)
                  _buildEdited()
                else if (onTap != null)
                  Icon(Icons.edit_outlined,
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
        SizedBox(height: 2),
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
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: ColorApp.mapAccent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(delta!, style: OneUiText.mapSimBadge),
        ),
        if (baseValue != null) ...[
          SizedBox(height: 3),
          Text('${LocaleKeys.mapSimulationBase} $baseValue',
              style: OneUiText.mapSimBase),
        ],
      ],
    );
  }
}
