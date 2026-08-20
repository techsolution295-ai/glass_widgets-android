import 'package:flutter/material.dart';

import '../../models/models.dart';

class WidgetCities {
  WidgetCities._();

  static const options = <(String, String)>[
    ('Local', ''),
    ('Karachi', 'Asia/Karachi'),
    ('Dubai', 'Asia/Dubai'),
    ('Istanbul', 'Europe/Istanbul'),
    ('London', 'Europe/London'),
    ('New York', 'America/New_York'),
    ('Tokyo', 'Asia/Tokyo'),
  ];

  static const _offsets = <String, Duration>{
    'Asia/Karachi': Duration(hours: 5),
    'Asia/Dubai': Duration(hours: 4),
    'Europe/Istanbul': Duration(hours: 3),
    'Europe/London': Duration(hours: 1),
    'America/New_York': Duration(hours: -4),
    'Asia/Tokyo': Duration(hours: 9),
  };

  static DateTime nowFor(GlassConfig config) {
    final tz = config.cityTz;
    if (tz.isEmpty) return DateTime.now();
    return DateTime.now().toUtc().add(_offsets[tz] ?? Duration.zero);
  }
}

class LedClockFace extends StatelessWidget {
  const LedClockFace({super.key, required this.config});

  final GlassConfig config;

  @override
  Widget build(BuildContext context) {
    final now = WidgetCities.nowFor(config);
    final hour = config.time24 ? now.hour : (now.hour % 12 == 0 ? 12 : now.hour % 12);
    final green = config.textColor;
    final solid = config.backgroundOpacity.clamp(0.35, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = !width.isFinite || width < 200;
        final padH = compact ? 8.0 : 18.0;
        final padV = compact ? 8.0 : 14.0;
        return Container(
          width: width.isFinite ? width : null,
          padding: EdgeInsets.fromLTRB(padH, padV, padH, compact ? 8 : 12),
          decoration: BoxDecoration(
            color: Color.lerp(const Color(0xFF111111), config.glassColor, 0.08)!.withValues(alpha: solid),
            borderRadius: BorderRadius.circular(config.borderRadius.clamp(16, 28)),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Unit(label: 'HOUR', value: hour.toString().padLeft(2, '0'), color: green, size: config.fontSize),
                _Colon(color: green, size: config.fontSize),
                _Unit(label: 'MIN', value: now.minute.toString().padLeft(2, '0'), color: green, size: config.fontSize),
                if (config.showSeconds) ...[
                  _Colon(color: green, size: config.fontSize),
                  _Unit(label: 'SEC', value: now.second.toString().padLeft(2, '0'), color: green, size: config.fontSize),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Unit extends StatelessWidget {
  const _Unit({required this.label, required this.value, required this.color, required this.size});

  final String label;
  final String value;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color.withValues(alpha: 0.85),
            fontSize: 8,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: size + 16,
            fontWeight: FontWeight.w600,
            height: 1,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _Colon extends StatelessWidget {
  const _Colon({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        ':',
        style: TextStyle(color: color, fontSize: size + 10, fontWeight: FontWeight.w300, height: 1),
      ),
    );
  }
}

class StudioLook {
  StudioLook._();

  static GlassConfig forItem(WidgetItem item, GlassConfig base) {
    if (item.id == 'clock_digital' || item.id == 'clock_premium' || item.id == 'clock_date' || item.id == 'clock_day') {
      return base.copyWith(
        look: 'led',
        style: GlassStyle.black,
        glassColor: const Color(0xFF000000),
        textColor: const Color(0xFF39FF14),
        showBorder: false,
        backgroundOpacity: base.backgroundOpacity < 0.4 ? 1 : base.backgroundOpacity,
        darkAppearance: true,
      );
    }
    return base.copyWith(look: 'glass');
  }

  static double fontFor(String sizeKey) => switch (sizeKey) {
        's' => 14,
        'l' => 28,
        _ => 20,
      };

  static double previewWidth(String sizeKey, double max) => switch (sizeKey) {
        's' => max * 0.62,
        'l' => max,
        _ => max * 0.84,
      };
}
