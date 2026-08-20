import 'package:flutter/material.dart';

enum IconTileStyle { filled, neon, outline, pastel, dark, clay }

class GeometricIconTile extends StatelessWidget {
  const GeometricIconTile({
    super.key,
    required this.glyph,
    required this.color,
    this.style = IconTileStyle.filled,
    this.darkGlyph = false,
    this.neon = false,
    this.showGlyph = true,
  });

  final String glyph;
  final Color color;
  final IconTileStyle style;
  final bool darkGlyph;
  final bool neon;
  final bool showGlyph;

  IconTileStyle get _style {
    if (neon) return IconTileStyle.neon;
    return style;
  }

  @override
  Widget build(BuildContext context) {
    final resolved = _style;
    final bg = switch (resolved) {
      IconTileStyle.neon => const Color(0xFF101018),
      IconTileStyle.outline => Colors.white,
      IconTileStyle.pastel => color,
      IconTileStyle.dark => color,
      IconTileStyle.clay => color,
      IconTileStyle.filled => color,
    };
    final fg = switch (resolved) {
      IconTileStyle.neon => color,
      IconTileStyle.outline => const Color(0xFF111118),
      IconTileStyle.pastel => Colors.white,
      IconTileStyle.dark => const Color(0xFFFFC2D4),
      IconTileStyle.clay => darkGlyph ? const Color(0xFF4A3728) : Colors.white,
      IconTileStyle.filled => darkGlyph ? const Color(0xFF1C1C22) : Colors.white,
    };

    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          gradient: resolved == IconTileStyle.clay || resolved == IconTileStyle.filled
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(bg, Colors.white, 0.28)!,
                    bg,
                    Color.lerp(bg, Colors.black, 0.14)!,
                  ],
                )
              : null,
          border: resolved == IconTileStyle.outline
              ? Border.all(color: const Color(0xFF1A1A1A), width: 2.2)
              : resolved == IconTileStyle.neon
                  ? Border.all(color: color.withValues(alpha: 0.35), width: 1)
                  : null,
          boxShadow: resolved == IconTileStyle.neon
              ? [BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 8)]
              : const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: showGlyph
            ? CustomPaint(
                painter: _GlyphPainter(glyph: glyph, color: fg, style: resolved),
              )
            : null,
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter({required this.glyph, required this.color, required this.style});

  final String glyph;
  final Color color;
  final IconTileStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = style == IconTileStyle.neon ? 2.3 : style == IconTileStyle.outline ? 2.1 : 1.9;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (style == IconTileStyle.neon) {
      canvas.drawCircle(
        size.center(Offset.zero),
        size.shortestSide * 0.42,
        Paint()
          ..color = color.withValues(alpha: 0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    final fill = Paint()..color = color;
    final c = size.center(Offset.zero);
    final s = size.shortestSide;

    void circle([double r = 0.18]) => canvas.drawCircle(c, s * r, paint);

    switch (glyph) {
      case 'clock':
        circle(0.28);
        canvas.drawLine(c, c + Offset(0, -s * 0.16), paint);
        canvas.drawLine(c, c + Offset(s * 0.12, s * 0.04), paint);
      case 'camera':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: c.translate(0, 3), width: s * 0.55, height: s * 0.38),
            const Radius.circular(6),
          ),
          paint,
        );
        canvas.drawCircle(c.translate(0, 3), s * 0.1, paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: c.translate(-s * 0.12, -s * 0.16), width: s * 0.16, height: s * 0.1),
            const Radius.circular(3),
          ),
          paint,
        );
      case 'music':
        canvas.drawCircle(c.translate(-s * 0.08, s * 0.14), s * 0.08, fill);
        canvas.drawLine(c.translate(-s * 0.01, s * 0.14), c.translate(-s * 0.01, -s * 0.2), paint);
        canvas.drawLine(c.translate(-s * 0.01, -s * 0.2), c.translate(s * 0.16, -s * 0.12), paint);
      case 'mail':
        final r = RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: s * 0.56, height: s * 0.38),
          const Radius.circular(5),
        );
        canvas.drawRRect(r, paint);
        canvas.drawLine(Offset(c.dx - s * 0.28, c.dy - s * 0.19), c, paint);
        canvas.drawLine(Offset(c.dx + s * 0.28, c.dy - s * 0.19), c, paint);
      case 'calendar':
        final r = RRect.fromRectAndRadius(
          Rect.fromCenter(center: c.translate(0, 2), width: s * 0.5, height: s * 0.46),
          const Radius.circular(6),
        );
        canvas.drawRRect(r, paint);
        canvas.drawLine(Offset(c.dx - s * 0.25, c.dy - s * 0.08), Offset(c.dx + s * 0.25, c.dy - s * 0.08), paint);
        canvas.drawLine(Offset(c.dx - s * 0.1, c.dy - s * 0.28), Offset(c.dx - s * 0.1, c.dy - s * 0.14), paint);
        canvas.drawLine(Offset(c.dx + s * 0.1, c.dy - s * 0.28), Offset(c.dx + s * 0.1, c.dy - s * 0.14), paint);
      case 'cloud':
        canvas.drawCircle(c.translate(-s * 0.1, 0), s * 0.14, paint);
        canvas.drawCircle(c.translate(s * 0.1, 0), s * 0.16, paint);
        canvas.drawCircle(c.translate(0, -s * 0.08), s * 0.12, paint);
      case 'gear':
        circle(0.12);
        circle(0.26);
      case 'heart':
        final path = Path()
          ..moveTo(c.dx, c.dy + s * 0.18)
          ..cubicTo(c.dx - s * 0.32, c.dy - 2, c.dx - s * 0.14, c.dy - s * 0.24, c.dx, c.dy - s * 0.06)
          ..cubicTo(c.dx + s * 0.14, c.dy - s * 0.24, c.dx + s * 0.32, c.dy - 2, c.dx, c.dy + s * 0.18);
        canvas.drawPath(path, paint);
      case 'star':
        canvas.drawCircle(c, s * 0.06, fill);
        for (var i = 0; i < 4; i++) {
          final a = i * 1.5708;
          canvas.drawLine(c + Offset.fromDirection(a, s * 0.1), c + Offset.fromDirection(a, s * 0.24), paint);
        }
      case 'phone':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: c, width: s * 0.32, height: s * 0.52),
            const Radius.circular(6),
          ),
          paint,
        );
        canvas.drawCircle(c.translate(0, s * 0.18), 1.6, fill);
      case 'flower':
        for (var i = 0; i < 5; i++) {
          final a = i * 1.2566 - 1.5708;
          canvas.drawCircle(c + Offset.fromDirection(a, s * 0.12), s * 0.08, paint);
        }
        canvas.drawCircle(c, s * 0.06, fill);
      case 'image':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: c, width: s * 0.5, height: s * 0.4),
            const Radius.circular(5),
          ),
          paint,
        );
        canvas.drawCircle(c.translate(-s * 0.12, -s * 0.06), s * 0.05, fill);
        canvas.drawLine(c.translate(-s * 0.16, s * 0.12), c.translate(s * 0.18, -s * 0.02), paint);
      case 'spark':
        canvas.drawLine(c.translate(0, -s * 0.22), c.translate(0, s * 0.22), paint);
        canvas.drawLine(c.translate(-s * 0.22, 0), c.translate(s * 0.22, 0), paint);
        canvas.drawLine(c.translate(-s * 0.14, -s * 0.14), c.translate(s * 0.14, s * 0.14), paint);
      default:
        circle(0.2);
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color || oldDelegate.style != style;
}
