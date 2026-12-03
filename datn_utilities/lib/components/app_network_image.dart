import 'package:flutter/material.dart';

/// Ảnh mạng dùng chung (theo rules: không dùng `Image.network` trực tiếp trong
/// feature). Đang tải thì hiện [placeholder]; lỗi tải hiện [errorWidget] (mặc
/// định [placeholder]).
///
/// [cacheWidth] / [cacheHeight] (px vật lý) giải mã ảnh ở đúng cỡ hiển thị thay
/// vì cỡ gốc: ảnh thumbnail trong danh sách dài tốn ít RAM và cuộn mượt hơn.
class AppNetworkImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget placeholder;
  final Widget? errorWidget;
  final int? cacheWidth;
  final int? cacheHeight;

  const AppNetworkImage({
    super.key,
    required this.url,
    required this.placeholder,
    this.errorWidget,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.cacheHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      gaplessPlayback: true,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : placeholder,
      errorBuilder: (_, __, ___) => errorWidget ?? placeholder,
    );
  }
}
