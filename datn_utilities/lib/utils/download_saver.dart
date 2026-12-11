import 'dart:io';

import 'package:flutter/services.dart';

class DownloadSaver {
  DownloadSaver._();

  static const MethodChannel _channel = MethodChannel('datn/downloads');

  static Future<String?> save(File file, String name, {String? mime}) async {
    if (!Platform.isAndroid) return null;
    return _channel.invokeMethod<String>(
        'save', {'path': file.path, 'name': name, 'mime': mime});
  }
}
