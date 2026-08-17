import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';

class WallpaperPainter extends CustomPainter {
  WallpaperPainter(this.item);

  final WallpaperItem item;

  Color get _base => item.colors[0];
  Color get _mid => item.colors.length > 1 ? item.colors[1] : item.colors[0];
  Color get _accent => item.colors.length > 2 ? item.colors[2] : _mid;

  @override
  void paint(Canvas canvas, Size size) {
    if (item.style == WallpaperStyle.texture) {
      _paintTexture(canvas, size);
      return;
    }
    if (item.style == WallpaperStyle.aesthetic) {
      _paintAesthetic(canvas, size);
      return;
    }

    switch (item.id) {
      case 'dark_aurora':
        _fill(canvas, size, [_base, const Color(0xFF0B1E24), _mid]);
        _auroraBand(canvas, size, _accent, 0.22, 0.08);
        _auroraBand(canvas, size, _mid, 0.48, -0.06);
        _auroraBand(canvas, size, _accent, 0.72, 0.1);
        _bloom(canvas, size, _accent, 0.22, Offset(size.width * 0.7, size.height * 0.18));
      case 'dark_violet':
        _fill(canvas, size, [_base, _mid, const Color(0xFF160E28)]);
        _softMesh(canvas, size, _accent, 5);
        _bloom(canvas, size, _accent, 0.28, Offset(size.width * 0.3, size.height * 0.35));
        _bloom(canvas, size, _mid, 0.2, Offset(size.width * 0.8, size.height * 0.7));
      case 'dark_ember':
        _fill(canvas, size, [_base, _mid, const Color(0xFF1A080C)]);
        _emberGlow(canvas, size);
        _bloom(canvas, size, _accent, 0.3, Offset(size.width * 0.5, size.height * 0.78));
      case 'dark_tide':
        _fill(canvas, size, [_base, _mid, const Color(0xFF071820)]);
        _waveLayers(canvas, size, _accent);
        _bloom(canvas, size, _accent, 0.18, Offset(size.width * 0.2, size.height * 0.25));
      case 'amoled_void':
        canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);
        _microGrain(canvas, size, Colors.white.withValues(alpha: 0.04));
        canvas.drawCircle(
          Offset(size.width * 0.5, size.height * 0.42),
          1.6,
          Paint()..color = Colors.white.withValues(alpha: 0.35),
        );
      case 'amoled_cyan':
        canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);
        _bloom(canvas, size, _accent, 0.35, Offset(size.width * 0.72, size.height * 0.78));
        _ring(canvas, size, _accent, size.shortestSide * 0.2, Offset(size.width * 0.72, size.height * 0.78));
      case 'amoled_rose':
        canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);
        _bloom(canvas, size, _accent, 0.4, Offset(size.width * 0.28, size.height * 0.68));
        _ring(canvas, size, _accent, size.shortestSide * 0.16, Offset(size.width * 0.28, size.height * 0.68));
      case 'amoled_ring':
        canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);
        _ring(canvas, size, _accent, size.shortestSide * 0.32, Offset(size.width * 0.5, size.height * 0.42));
        _ring(canvas, size, _accent.withValues(alpha: 0.35), size.shortestSide * 0.42, Offset(size.width * 0.5, size.height * 0.42));
        _bloom(canvas, size, _accent, 0.12, Offset(size.width * 0.5, size.height * 0.42));
      case 'min_line':
        _fill(canvas, size, [_base, _mid, _base]);
        canvas.drawLine(
          Offset(size.width * 0.16, size.height * 0.7),
          Offset(size.width * 0.84, size.height * 0.7),
          Paint()
            ..color = _accent
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(size.width * 0.84, size.height * 0.7), 3.5, Paint()..color = _accent);
      case 'min_dot':
        _fill(canvas, size, [_base, _mid, _base]);
        canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.42), 8, Paint()..color = _accent);
        _bloom(canvas, size, _accent, 0.18, Offset(size.width * 0.5, size.height * 0.42));
      case 'min_split':
        canvas.drawRect(Offset.zero & size, Paint()..color = _base);
        canvas.drawRect(
          Rect.fromLTWH(0, size.height * 0.58, size.width, size.height * 0.42),
          Paint()..color = _mid,
        );
        canvas.drawLine(
          Offset(size.width * 0.18, size.height * 0.58),
          Offset(size.width * 0.82, size.height * 0.58),
          Paint()
            ..color = _accent.withValues(alpha: 0.55)
            ..strokeWidth = 1.4,
        );
      default:
        _fill(canvas, size, [_base, _mid, _base]);
        _bloom(canvas, size, _accent, 0.25, Offset(size.width * 0.5, size.height * 0.4));
    }
  }

  void _paintTexture(Canvas canvas, Size size) {
    _fill(canvas, size, [_base, _mid, _base]);
    _microGrain(canvas, size, _accent.withValues(alpha: item.id == 'tex_paper' ? 0.12 : 0.08), count: 420);
    _fiberLines(canvas, size, _accent.withValues(alpha: 0.06));
    if (item.id == 'tex_slate') {
      _bloom(canvas, size, _accent, 0.12, Offset(size.width * 0.7, size.height * 0.25));
    }
    if (item.id == 'tex_coral') {
      _bloom(canvas, size, _accent, 0.18, Offset(size.width * 0.35, size.height * 0.6));
    }
    if (item.id == 'tex_paper') {
      _softMesh(canvas, size, _accent.withValues(alpha: 0.35), 3);
    }
  }

  void _paintAesthetic(Canvas canvas, Size size) {
    _fillVertical(canvas, size, [_base, _mid, _accent]);
    _bloom(canvas, size, Colors.white, 0.12, Offset(size.width * 0.5, size.height * 0.2));
    _bloom(canvas, size, _accent, 0.22, Offset(size.width * 0.3, size.height * 0.55));
    _bloom(canvas, size, _mid, 0.18, Offset(size.width * 0.75, size.height * 0.7));
    _horizonGlow(canvas, size, _accent);
  }

  void _fill(Canvas canvas, Size size, List<Color> colors) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(Offset.zero & size),
    );
  }

  void _fillVertical(Canvas canvas, Size size, List<Color> colors) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(Offset.zero & size),
    );
  }

  void _bloom(Canvas canvas, Size size, Color color, double opacity, Offset center) {
    final r = size.shortestSide * 0.48;
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: opacity), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
  }

  void _ring(Canvas canvas, Size size, Color color, double radius, Offset center) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = color.withValues(alpha: 0.75),
    );
  }

  void _auroraBand(Canvas canvas, Size size, Color color, double yFactor, double tilt) {
    final path = Path();
    final y = size.height * yFactor;
    path.moveTo(-40, y);
    for (var i = 0; i <= 12; i++) {
      final x = size.width * (i / 12);
      final wave = math.sin(i * 0.9) * size.height * 0.04;
      path.lineTo(x, y + wave + tilt * x);
    }
    path.lineTo(size.width + 40, size.height);
    path.lineTo(-40, size.height);
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
  }

  void _softMesh(Canvas canvas, Size size, Color color, int lines) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.12);
    for (var i = 0; i < lines; i++) {
      final y = size.height * (0.2 + i * 0.12);
      final path = Path()..moveTo(0, y);
      path.quadraticBezierTo(size.width * 0.5, y - 30 + i * 8, size.width, y + 20);
      canvas.drawPath(path, paint);
    }
  }

  void _emberGlow(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.45);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            _accent.withValues(alpha: 0.18),
            _mid.withValues(alpha: 0.35),
          ],
        ).createShader(rect),
    );
  }

  void _waveLayers(Canvas canvas, Size size, Color color) {
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.55 + i * 0.08);
      final path = Path()..moveTo(0, y);
      for (var x = 0.0; x <= size.width; x += 24) {
        path.lineTo(x, y + math.sin((x / size.width) * math.pi * 2 + i) * 14);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = color.withValues(alpha: 0.18 - i * 0.03),
      );
    }
  }

  void _microGrain(Canvas canvas, Size size, Color color, {int count = 120}) {
    final paint = Paint()..color = color;
    final rng = math.Random(item.id.hashCode);
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        rng.nextDouble() * 1.2 + 0.4,
        paint,
      );
    }
  }

  void _fiberLines(Canvas canvas, Size size, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.8;
    final rng = math.Random(item.id.hashCode + 9);
    for (var i = 0; i < 50; i++) {
      final y = rng.nextDouble() * size.height;
      final x0 = rng.nextDouble() * size.width;
      canvas.drawLine(Offset(x0, y), Offset(x0 + rng.nextDouble() * 40 + 10, y + rng.nextDouble() * 2 - 1), paint);
    }
  }

  void _horizonGlow(Canvas canvas, Size size, Color color) {
    final rect = Rect.fromLTWH(0, size.height * 0.42, size.width, size.height * 0.2);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            color.withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(WallpaperPainter oldDelegate) => oldDelegate.item.id != item.id;
}

class WallpaperArt extends StatelessWidget {
  const WallpaperArt({super.key, required this.item, this.fit = BoxFit.cover});

  final WallpaperItem item;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (item.hasAsset) {
      return Image.asset(
        item.assetPath!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => CustomPaint(
          painter: WallpaperPainter(item),
          child: const SizedBox.expand(),
        ),
      );
    }
    return CustomPaint(painter: WallpaperPainter(item), child: const SizedBox.expand());
  }
}

Future<ui.Image> renderWallpaper(WallpaperItem item, {int width = 1080, int height = 1920}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = Size(width.toDouble(), height.toDouble());

  if (item.hasAsset) {
    try {
      final data = await rootBundle.load(item.assetPath!);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: width,
        targetHeight: height,
      );
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
      final scale = math.max(size.width / src.width, size.height / src.height);
      final w = src.width * scale;
      final h = src.height * scale;
      final dst = Rect.fromLTWH((size.width - w) / 2, (size.height - h) / 2, w, h);
      canvas.drawImageRect(image, src, dst, Paint()..filterQuality = FilterQuality.high);
      image.dispose();
    } catch (_) {
      WallpaperPainter(item).paint(canvas, size);
    }
  } else {
    WallpaperPainter(item).paint(canvas, size);
  }

  final picture = recorder.endRecording();
  return picture.toImage(width, height);
}
