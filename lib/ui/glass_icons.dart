import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Custom glass-style icons — drawn locally for a premium look.
enum GlassGlyph {
  menu,
  search,
  heart,
  heartFilled,
  clock,
  battery,
  calendar,
  photo,
  quotes,
  more,
  music,
  compass,
  spark,
  fire,
  chevron,
  home,
  widgets,
  wallpaper,
  settings,
  bolt,
  play,
  launch,
}

class GlassIcon extends StatelessWidget {
  const GlassIcon(
    this.glyph, {
    super.key,
    this.size = 22,
    this.color = Colors.white,
    this.stroke = 1.7,
  });

  final GlassGlyph glyph;
  final double size;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GlassIconPainter(glyph: glyph, color: color, stroke: stroke),
      ),
    );
  }
}

class GlassIconBadge extends StatelessWidget {
  const GlassIconBadge({
    super.key,
    required this.glyph,
    required this.color,
    this.size = 44,
    this.iconSize = 22,
  });

  final GlassGlyph glyph;
  final Color color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.35),
            color.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 14,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Center(child: GlassIcon(glyph, size: iconSize, color: color, stroke: 1.9)),
    );
  }
}

class _GlassIconPainter extends CustomPainter {
  _GlassIconPainter({required this.glyph, required this.color, required this.stroke});

  final GlassGlyph glyph;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final s = size.shortestSide;
    final c = Offset(s / 2, s / 2);

    switch (glyph) {
      case GlassGlyph.menu:
        for (final y in [s * 0.32, s * 0.5, s * 0.68]) {
          canvas.drawLine(Offset(s * 0.22, y), Offset(s * 0.78, y), p);
        }
      case GlassGlyph.search:
        canvas.drawCircle(Offset(s * 0.42, s * 0.42), s * 0.24, p);
        canvas.drawLine(Offset(s * 0.6, s * 0.6), Offset(s * 0.78, s * 0.78), p..strokeWidth = stroke + 0.3);
      case GlassGlyph.heart:
      case GlassGlyph.heartFilled:
        final path = Path()
          ..moveTo(c.dx, s * 0.72)
          ..cubicTo(s * 0.18, s * 0.52, s * 0.14, s * 0.28, s * 0.34, s * 0.24)
          ..cubicTo(s * 0.46, s * 0.22, s * 0.5, s * 0.32, c.dx, s * 0.4)
          ..cubicTo(s * 0.5, s * 0.32, s * 0.54, s * 0.22, s * 0.66, s * 0.24)
          ..cubicTo(s * 0.86, s * 0.28, s * 0.82, s * 0.52, c.dx, s * 0.72);
        canvas.drawPath(path, glyph == GlassGlyph.heartFilled ? fill : p);
      case GlassGlyph.clock:
        canvas.drawCircle(c, s * 0.34, p);
        canvas.drawLine(c, Offset(c.dx, c.dy - s * 0.18), p);
        canvas.drawLine(c, Offset(c.dx + s * 0.16, c.dy + s * 0.06), p);
        canvas.drawCircle(c, s * 0.04, fill);
      case GlassGlyph.battery:
        final body = RRect.fromRectAndRadius(
          Rect.fromLTWH(s * 0.18, s * 0.32, s * 0.54, s * 0.36),
          Radius.circular(s * 0.06),
        );
        canvas.drawRRect(body, p);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.24, s * 0.38, s * 0.34, s * 0.24),
            Radius.circular(s * 0.04),
          ),
          fill..color = color.withValues(alpha: 0.85),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.74, s * 0.4, s * 0.08, s * 0.2),
            Radius.circular(s * 0.03),
          ),
          fill,
        );
      case GlassGlyph.calendar:
        final cal = RRect.fromRectAndRadius(
          Rect.fromLTWH(s * 0.2, s * 0.26, s * 0.6, s * 0.54),
          Radius.circular(s * 0.08),
        );
        canvas.drawRRect(cal, p);
        canvas.drawLine(Offset(s * 0.2, s * 0.42), Offset(s * 0.8, s * 0.42), p);
        canvas.drawLine(Offset(s * 0.34, s * 0.18), Offset(s * 0.34, s * 0.32), p);
        canvas.drawLine(Offset(s * 0.66, s * 0.18), Offset(s * 0.66, s * 0.32), p);
        canvas.drawCircle(Offset(s * 0.38, s * 0.58), s * 0.035, fill);
        canvas.drawCircle(Offset(s * 0.52, s * 0.58), s * 0.035, fill);
        canvas.drawCircle(Offset(s * 0.66, s * 0.58), s * 0.035, fill);
      case GlassGlyph.photo:
        final frame = RRect.fromRectAndRadius(
          Rect.fromLTWH(s * 0.18, s * 0.24, s * 0.64, s * 0.52),
          Radius.circular(s * 0.08),
        );
        canvas.drawRRect(frame, p);
        canvas.drawCircle(Offset(s * 0.36, s * 0.4), s * 0.06, p);
        final mountain = Path()
          ..moveTo(s * 0.22, s * 0.7)
          ..lineTo(s * 0.42, s * 0.48)
          ..lineTo(s * 0.55, s * 0.6)
          ..lineTo(s * 0.7, s * 0.44)
          ..lineTo(s * 0.82, s * 0.7);
        canvas.drawPath(mountain, p);
      case GlassGlyph.quotes:
        canvas.drawArc(Rect.fromCircle(center: Offset(s * 0.34, s * 0.42), radius: s * 0.14), math.pi * 0.2, math.pi * 1.1, false, p);
        canvas.drawArc(Rect.fromCircle(center: Offset(s * 0.62, s * 0.42), radius: s * 0.14), math.pi * 0.2, math.pi * 1.1, false, p);
        canvas.drawCircle(Offset(s * 0.34, s * 0.58), s * 0.05, fill);
        canvas.drawCircle(Offset(s * 0.62, s * 0.58), s * 0.05, fill);
      case GlassGlyph.more:
        for (final x in [0.28, 0.5, 0.72]) {
          for (final y in [0.28, 0.5, 0.72]) {
            if (x == 0.72 && y == 0.72) continue;
            canvas.drawCircle(Offset(s * x, s * y), s * 0.055, fill);
          }
        }
        canvas.drawCircle(Offset(s * 0.72, s * 0.72), s * 0.055, fill);
      case GlassGlyph.music:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(s * 0.28, s * 0.22, s * 0.12, s * 0.42), Radius.circular(s * 0.04)),
          fill,
        );
        canvas.drawLine(Offset(s * 0.4, s * 0.24), Offset(s * 0.72, s * 0.2), p..strokeWidth = stroke + 0.4);
        canvas.drawLine(Offset(s * 0.72, s * 0.2), Offset(s * 0.72, s * 0.55), p);
        canvas.drawOval(Rect.fromCenter(center: Offset(s * 0.3, s * 0.68), width: s * 0.22, height: s * 0.16), fill);
        canvas.drawOval(Rect.fromCenter(center: Offset(s * 0.68, s * 0.6), width: s * 0.22, height: s * 0.16), fill);
      case GlassGlyph.compass:
        canvas.drawCircle(c, s * 0.34, p);
        final needle = Path()
          ..moveTo(c.dx, c.dy - s * 0.26)
          ..lineTo(c.dx - s * 0.08, c.dy + s * 0.08)
          ..lineTo(c.dx + s * 0.08, c.dy + s * 0.08)
          ..close();
        canvas.drawPath(needle, fill);
      case GlassGlyph.spark:
        for (var i = 0; i < 4; i++) {
          final a = i * math.pi / 2;
          canvas.drawLine(
            c + Offset(math.cos(a), math.sin(a)) * s * 0.1,
            c + Offset(math.cos(a), math.sin(a)) * s * 0.34,
            p,
          );
        }
        for (var i = 0; i < 4; i++) {
          final a = i * math.pi / 2 + math.pi / 4;
          canvas.drawLine(
            c + Offset(math.cos(a), math.sin(a)) * s * 0.08,
            c + Offset(math.cos(a), math.sin(a)) * s * 0.22,
            p..strokeWidth = stroke - 0.3,
          );
        }
      case GlassGlyph.fire:
        final flame = Path()
          ..moveTo(c.dx, s * 0.78)
          ..cubicTo(s * 0.18, s * 0.55, s * 0.28, s * 0.35, c.dx, s * 0.18)
          ..cubicTo(s * 0.72, s * 0.35, s * 0.82, s * 0.55, c.dx, s * 0.78);
        canvas.drawPath(flame, p);
        canvas.drawCircle(Offset(c.dx, s * 0.58), s * 0.08, p);
      case GlassGlyph.chevron:
        canvas.drawLine(Offset(s * 0.38, s * 0.28), Offset(s * 0.62, s * 0.5), p);
        canvas.drawLine(Offset(s * 0.62, s * 0.5), Offset(s * 0.38, s * 0.72), p);
      case GlassGlyph.home:
        final roof = Path()
          ..moveTo(s * 0.18, s * 0.48)
          ..lineTo(c.dx, s * 0.22)
          ..lineTo(s * 0.82, s * 0.48);
        canvas.drawPath(roof, p);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(s * 0.28, s * 0.48, s * 0.44, s * 0.3), Radius.circular(s * 0.04)),
          p,
        );
      case GlassGlyph.widgets:
        for (final rect in [
          Rect.fromLTWH(s * 0.2, s * 0.2, s * 0.26, s * 0.26),
          Rect.fromLTWH(s * 0.54, s * 0.2, s * 0.26, s * 0.26),
          Rect.fromLTWH(s * 0.2, s * 0.54, s * 0.26, s * 0.26),
          Rect.fromLTWH(s * 0.54, s * 0.54, s * 0.26, s * 0.26),
        ]) {
          canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(s * 0.05)), p);
        }
      case GlassGlyph.wallpaper:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(s * 0.18, s * 0.24, s * 0.64, s * 0.52), Radius.circular(s * 0.08)),
          p,
        );
        canvas.drawCircle(Offset(s * 0.68, s * 0.38), s * 0.06, p);
        canvas.drawLine(Offset(s * 0.24, s * 0.68), Offset(s * 0.48, s * 0.46), p);
        canvas.drawLine(Offset(s * 0.48, s * 0.46), Offset(s * 0.76, s * 0.68), p);
      case GlassGlyph.settings:
        canvas.drawCircle(c, s * 0.14, p);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            c + Offset(math.cos(a), math.sin(a)) * s * 0.22,
            c + Offset(math.cos(a), math.sin(a)) * s * 0.34,
            p,
          );
        }
      case GlassGlyph.bolt:
        final bolt = Path()
          ..moveTo(s * 0.58, s * 0.16)
          ..lineTo(s * 0.34, s * 0.5)
          ..lineTo(s * 0.48, s * 0.5)
          ..lineTo(s * 0.4, s * 0.84)
          ..lineTo(s * 0.68, s * 0.46)
          ..lineTo(s * 0.54, s * 0.46)
          ..close();
        canvas.drawPath(bolt, fill);
      case GlassGlyph.play:
        final tri = Path()
          ..moveTo(s * 0.34, s * 0.24)
          ..lineTo(s * 0.76, s * 0.5)
          ..lineTo(s * 0.34, s * 0.76)
          ..close();
        canvas.drawPath(tri, fill);
      case GlassGlyph.launch:
        final rocket = Path()
          ..moveTo(c.dx, s * 0.16)
          ..lineTo(s * 0.68, s * 0.55)
          ..lineTo(s * 0.58, s * 0.58)
          ..lineTo(s * 0.62, s * 0.78)
          ..lineTo(c.dx, s * 0.68)
          ..lineTo(s * 0.38, s * 0.78)
          ..lineTo(s * 0.42, s * 0.58)
          ..lineTo(s * 0.32, s * 0.55)
          ..close();
        canvas.drawPath(rocket, p);
        canvas.drawCircle(Offset(c.dx, s * 0.42), s * 0.05, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _GlassIconPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color || oldDelegate.stroke != stroke;
}

/// Cupertino fallbacks where they look sharper in nav.
IconData cupertinoFor(GlassGlyph glyph) => switch (glyph) {
      GlassGlyph.home => CupertinoIcons.house_fill,
      GlassGlyph.widgets => CupertinoIcons.square_grid_2x2_fill,
      GlassGlyph.wallpaper => CupertinoIcons.photo_fill_on_rectangle_fill,
      GlassGlyph.heart => CupertinoIcons.heart,
      GlassGlyph.heartFilled => CupertinoIcons.heart_fill,
      GlassGlyph.settings => CupertinoIcons.settings,
      GlassGlyph.search => CupertinoIcons.search,
      GlassGlyph.menu => CupertinoIcons.line_horizontal_3,
      _ => CupertinoIcons.circle,
    };
