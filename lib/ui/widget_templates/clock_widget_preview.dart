import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../models/widget_template.dart';
import '../gallery/widget_faces.dart';
import 'preview_shell.dart';
import 'style_kit.dart';

class ClockWidgetPreview extends StatefulWidget {
  const ClockWidgetPreview({super.key, required this.template});

  final WidgetTemplate template;

  @override
  State<ClockWidgetPreview> createState() => _ClockWidgetPreviewState();
}

class _ClockWidgetPreviewState extends State<ClockWidgetPreview> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(covariant ClockWidgetPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.template.configuration.showSeconds != widget.template.configuration.showSeconds) {
      _arm();
    }
  }

  void _arm() {
    _timer?.cancel();
    final seconds = widget.template.configuration.showSeconds ||
        widget.template.previewType == 'clockMinimal' ||
        widget.template.previewType == 'clockLarge' ||
        widget.template.configuration.look == 'led';
    _timer = Timer.periodic(Duration(milliseconds: seconds ? 500 : 15000), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.template.configuration;
    final type = widget.template.previewType;
    if (cfg.look == 'led' || type == 'clockRetro' || type == 'clockNeon') {
      return LedClockFace(config: cfg);
    }
    if (type == 'clockMinimal' || type == 'clockLarge') {
      return PreviewShell(
        config: cfg,
        child: CustomPaint(painter: _AnalogPainter(cfg.textColor, cfg.accentColor), child: const SizedBox.expand()),
      );
    }

    final now = WidgetCities.nowFor(cfg);
    final timePattern = cfg.showSeconds
        ? (cfg.time24 ? 'HH:mm:ss' : 'h:mm:ss a')
        : (cfg.time24 ? 'HH:mm' : 'h:mm a');
    final time = DateFormat(timePattern).format(now);
    String date;
    try {
      date = DateFormat(cfg.dateFormat).format(now);
    } catch (_) {
      date = DateFormat('EEE d MMM').format(now);
    }
    return PreviewShell(
      config: cfg,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              time,
              style: WidgetFonts.apply(cfg, color: cfg.textColor, fontSize: 32, height: 1, letterSpacing: -0.8),
            ),
            if (cfg.showDate) ...[
              const SizedBox(height: 4),
              Text(
                date.toUpperCase(),
                style: WidgetFonts.apply(
                  cfg,
                  color: cfg.textColor.withValues(alpha: 0.72),
                  fontSize: 12,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnalogPainter extends CustomPainter {
  _AnalogPainter(this.color, this.accent);

  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 6;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color.withValues(alpha: 0.35);
    canvas.drawCircle(c, r, ring);
    final now = DateTime.now();
    final hour = ((now.hour % 12) + now.minute / 60) * 30 * 3.14159 / 180;
    final minute = now.minute * 6 * 3.14159 / 180;
    final second = now.second * 6 * 3.14159 / 180;
    final hand = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c, c + Offset.fromDirection(hour - 1.5708, r * 0.5), hand);
    canvas.drawLine(c, c + Offset.fromDirection(minute - 1.5708, r * 0.72), hand..strokeWidth = 1.5);
    canvas.drawLine(
      c,
      c + Offset.fromDirection(second - 1.5708, r * 0.78),
      Paint()
        ..color = accent
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, 3, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _AnalogPainter oldDelegate) => true;
}
