import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/widget_template.dart';
import 'preview_shell.dart';

class PhotoWidgetPreview extends StatelessWidget {
  const PhotoWidgetPreview({super.key, required this.template, this.photoPath});

  final WidgetTemplate template;
  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final cfg = template.configuration;
    final round = template.previewType == 'photoRound' || cfg.frameStyle == 'circle';
    final stack = template.previewType == 'photoStack';
    final radius = switch (cfg.frameStyle) {
      'circle' => 99.0,
      'pill' => 28.0,
      'square' => 6.0,
      _ => round
          ? 28.0
          : template.previewType == 'photoMinimal'
              ? 10.0
              : cfg.borderRadius.clamp(8.0, 28.0),
    };
    final alignment = switch (cfg.photoAlignment) {
      'top' => Alignment.topCenter,
      'fill' => Alignment.center,
      _ => Alignment.center,
    };
    final fit = cfg.photoAlignment == 'fill' ? BoxFit.cover : BoxFit.cover;
    final file = photoPath == null ? null : File(photoPath!);
    final hasFile = file != null && file.existsSync();
    final art = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasFile)
            Image.file(file, fit: fit, alignment: alignment, errorBuilder: (_, _, _) => CustomPaint(painter: _ScenePainter(template.id.hashCode)))
          else
            CustomPaint(painter: _ScenePainter(template.id.hashCode), child: const SizedBox.expand()),
          if (cfg.overlayColor.a > 0) ColoredBox(color: cfg.overlayColor.withValues(alpha: cfg.overlayColor.a * 0.55)),
        ],
      ),
    );
    if (!stack) {
      return PreviewShell(
        config: cfg,
        padding: EdgeInsets.all(template.previewType == 'photoMinimal' ? 4 : 8),
        child: art,
      );
    }
    return PreviewShell(
      config: cfg,
      padding: const EdgeInsets.all(10),
      child: Stack(
        children: [
          Positioned.fill(
            child: Transform.rotate(
              angle: -0.08,
              child: Opacity(opacity: 0.45, child: art),
            ),
          ),
          Positioned.fill(
            child: Transform.rotate(angle: 0.04, child: art),
          ),
        ],
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.seed);

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: seed.isEven
            ? const [Color(0xFF9EC9FF), Color(0xFFFFE4C9)]
            : const [Color(0xFFC9B8FF), Color(0xFFFFD6E8)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);
    final hill = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.5, size.width, size.height * 0.68)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF5A8F6A));
    canvas.drawCircle(
      Offset(size.width * 0.74, size.height * 0.28),
      size.shortestSide * 0.12,
      Paint()..color = const Color(0xFFFFF1B8),
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) => oldDelegate.seed != seed;
}
