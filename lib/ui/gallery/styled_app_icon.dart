import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../models/models.dart';
import 'geometric_icons.dart';
import 'pack_style.dart';
import '../../models/content_models.dart';

/// Real launcher icon drawn inside the same tile style as the home preview.
class StyledAppIcon extends StatelessWidget {
  const StyledAppIcon({
    super.key,
    required this.color,
    required this.style,
    this.app,
    this.fallbackGlyph = 'spark',
  });

  final Color color;
  final IconTileStyle style;
  final InstalledApp? app;
  final String fallbackGlyph;

  @override
  Widget build(BuildContext context) {
    final bytes = app?.iconBytes;
    final hasIcon = bytes != null && bytes.isNotEmpty;
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GeometricIconTile(
            glyph: fallbackGlyph,
            color: color,
            style: style,
            showGlyph: !hasIcon,
          ),
          if (hasIcon)
            Padding(
              padding: const EdgeInsets.all(7),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(
                  Uint8List.fromList(bytes),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class IconStyleRenderer {
  IconStyleRenderer._();

  static Future<Uint8List> renderPng({
    required ContentItem pack,
    required int index,
    List<int>? appIcon,
    int size = 192,
  }) async {
    final style = PackStyle.tileStyle(pack);
    final color = PackStyle.tileColor(pack, index);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final rect = Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble());
    final radius = size * 0.22;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    final bg = switch (style) {
      IconTileStyle.neon => const Color(0xFF101018),
      IconTileStyle.outline => Colors.white,
      IconTileStyle.pastel => color,
      IconTileStyle.dark => color,
      IconTileStyle.clay => color,
      IconTileStyle.filled => color,
    };

    final paint = Paint()..color = bg;
    if (style == IconTileStyle.clay || style == IconTileStyle.filled) {
      paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(bg, Colors.white, 0.28)!,
          bg,
          Color.lerp(bg, Colors.black, 0.14)!,
        ],
      ).createShader(rect);
    }
    canvas.drawRRect(rrect, paint);

    if (style == IconTileStyle.outline) {
      canvas.drawRRect(
        rrect.deflate(2),
        Paint()
          ..color = const Color(0xFF1A1A1A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }

    if (appIcon != null && appIcon.isNotEmpty) {
      try {
        final codec = await ui.instantiateImageCodec(
          Uint8List.fromList(appIcon),
          targetWidth: (size * 0.64).round(),
        );
        final frame = await codec.getNextFrame();
        final image = frame.image;
        final inset = size * 0.18;
        final dst = Rect.fromLTWH(inset, inset, size - inset * 2, size - inset * 2);
        canvas.save();
        canvas.clipRRect(RRect.fromRectAndRadius(dst, Radius.circular(size * 0.14)));
        canvas.drawImageRect(
          image,
          Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
          dst,
          Paint()..filterQuality = FilterQuality.high,
        );
        canvas.restore();
        image.dispose();
      } catch (_) {}
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(size, size);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }
}
