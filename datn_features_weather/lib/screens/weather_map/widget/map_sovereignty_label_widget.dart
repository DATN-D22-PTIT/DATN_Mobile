import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/map_config_model.dart';

/// Nhãn chủ quyền trên bản đồ, căn giữa tại toạ độ của nhãn.
/// 'Quần đảo Hoàng Sa (TP. Đà Nẵng)' -> tên ở dòng 1, đơn vị quản lý ở dòng 2.
class MapSovereigntyLabelWidget extends StatelessWidget {
  final SovereigntyLabelModel label;

  const MapSovereigntyLabelWidget({super.key, required this.label});

  static final RegExp _nameUnit = RegExp(r'^(.*?)\s*(\(.*\))$');

  @override
  Widget build(BuildContext context) {
    if (label.isSea) {
      return Opacity(
        opacity: 0.75,
        child: Text(label.text, style: OneUiText.mapSovereigntySea, maxLines: 1),
      );
    }
    final RegExpMatch? m = _nameUnit.firstMatch(label.text);
    return Text.rich(
      TextSpan(
        children: m == null
            ? [TextSpan(text: label.text, style: OneUiText.mapSovereigntyName)]
            : [
                TextSpan(text: m.group(1), style: OneUiText.mapSovereigntyName),
                const TextSpan(text: '\n'),
                TextSpan(text: m.group(2), style: OneUiText.mapSovereigntyUnit),
              ],
      ),
      textAlign: TextAlign.center,
      softWrap: false,
    );
  }
}
