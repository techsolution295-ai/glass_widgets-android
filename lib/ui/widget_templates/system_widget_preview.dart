import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/widget_template.dart';
import 'preview_shell.dart';
import 'style_kit.dart';

class SystemWidgetPreview extends StatelessWidget {
  const SystemWidgetPreview({super.key, required this.template});

  final WidgetTemplate template;

  @override
  Widget build(BuildContext context) {
    final cfg = template.configuration;
    if (template.previewType == 'sysShortcut' || template.previewType == 'customFav' || template.previewType == 'customQuick') {
      return PreviewShell(
        config: cfg,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(WidgetIcons.of(cfg.iconName == 'star' ? 'home' : cfg.iconName), color: cfg.accentColor, size: 22),
              const SizedBox(width: 8),
              Text(
                template.previewType == 'customQuick' ? 'Quick launch' : 'App',
                style: TextStyle(color: cfg.textColor, fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }
    if (template.previewType == 'customDay') {
      final now = DateTime.now();
      const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
      return PreviewShell(
        config: cfg,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(days[now.weekday - 1], style: TextStyle(color: cfg.textColor, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.2)),
              Text('${now.day}', style: TextStyle(color: cfg.textColor, fontWeight: FontWeight.w700, fontSize: 32, height: 1.05)),
            ],
          ),
        ),
      );
    }
    return PreviewShell(
      config: cfg,
      child: CustomPaint(painter: _NeedlePainter(cfg.textColor), child: const SizedBox.expand()),
    );
  }
}

class _NeedlePainter extends CustomPainter {
  _NeedlePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 8;
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = color.withValues(alpha: 0.35));
    final path = Path()
      ..moveTo(c.dx, c.dy - r + 8)
      ..lineTo(c.dx - 5, c.dy + 6)
      ..lineTo(c.dx + 5, c.dy + 6)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(18 * math.pi / 180);
    canvas.drawLine(Offset.zero, Offset(0, r * 0.45), Paint()..color = color.withValues(alpha: 0.5)..strokeWidth = 1.2);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NeedlePainter oldDelegate) => oldDelegate.color != color;
}
