import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

/// Cụm nút phóng to (+) / thu nhỏ (−) bản đồ, cùng kiểu nút trắng 95% của Figma,
/// đặt dưới nút chọn lớp dữ liệu.
class MapZoomControlWidget extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const MapZoomControlWidget({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      decoration: BoxDecoration(
        color: ColorApp.mapButton,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: ColorApp.mapShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildButton(Icons.add, onZoomIn),
            Container(width: 24, height: 1, color: ColorApp.mapDivider),
            _buildButton(Icons.remove, onZoomOut),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(icon, size: 20, color: ColorApp.mapTextPrimary),
      ),
    );
  }
}
