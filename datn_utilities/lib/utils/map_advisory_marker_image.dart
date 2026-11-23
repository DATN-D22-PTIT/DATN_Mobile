import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../resources/app_svgs.dart';
import '../resources/map_web_icons.dart';
import '../theme/color_app.dart';

/// MapLibre yêu cầu bitmap cho style image: raster hóa đúng SVG web theo mật độ pixel của thiết bị.
Future<Uint8List> mapAdvisoryMarkerImage(IconData icon,
    {required bool danger, double pixelRatio = 3}) async {
  final asset =
      MapWebIcons.assets[icon] ?? MapWebIcons.assets[MapWebIcons.warning]!;
  final picture = await vg.loadPicture(
      SvgAssetLoader(asset, packageName: AppSvgs.package), null);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)..scale(pixelRatio);
  canvas.drawRRect(
      ui.RRect.fromRectAndRadius(
          const ui.Rect.fromLTWH(0, 0, 22, 22), const ui.Radius.circular(6)),
      ui.Paint()
        ..color =
            danger ? ColorApp.mapAlertDangerBg : ColorApp.mapAlertWarningBg);
  canvas.save();
  canvas.translate(4, 4);
  canvas.scale(14 / picture.size.width, 14 / picture.size.height);
  canvas.saveLayer(
      ui.Rect.fromLTWH(0, 0, picture.size.width, picture.size.height),
      ui.Paint()
        ..colorFilter = ui.ColorFilter.mode(
            danger ? ColorApp.mapAlertDanger : ColorApp.mapAlertWarning,
            ui.BlendMode.srcIn));
  canvas.drawPicture(picture.picture);
  canvas.restore();
  canvas.restore();
  final recorded = recorder.endRecording();
  final image = await recorded.toImage(
      (22 * pixelRatio).round(), (22 * pixelRatio).round());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  recorded.dispose();
  picture.picture.dispose();
  return bytes!.buffer.asUint8List();
}
