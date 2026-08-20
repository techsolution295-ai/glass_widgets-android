import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

class LocalMediaStore {
  LocalMediaStore._();

  static Future<Directory> _dir() async {
    final root = await getApplicationDocumentsDirectory();
    final folder = Directory('${root.path}/widget_photos');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return folder;
  }

  static Future<String?> persistFile(String sourcePath) async {
    try {
      final src = File(sourcePath);
      if (!await src.exists()) return null;
      final dest = File('${(await _dir()).path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await src.copy(dest.path);
      return dest.path;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> persistBytes(Uint8List bytes, {String ext = 'png'}) async {
    try {
      final dest = File('${(await _dir()).path}/${DateTime.now().millisecondsSinceEpoch}.$ext');
      await dest.writeAsBytes(bytes, flush: true);
      return dest.path;
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List?> capturePng(GlobalKey key, {double pixelRatio = 2}) async {
    try {
      final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }
}
