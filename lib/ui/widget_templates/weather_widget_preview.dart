import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../models/widget_template.dart';
import '../gallery/widget_faces.dart';
import 'preview_shell.dart';
import 'style_kit.dart';

class WeatherWidgetPreview extends StatelessWidget {
  const WeatherWidgetPreview({super.key, required this.template});

  final WidgetTemplate template;

  @override
  Widget build(BuildContext context) {
    final cfg = template.configuration;
    final now = WidgetCities.nowFor(cfg);
    final hour = now.hour;
    final day = hour >= 6 && hour < 18;
    final fallback = day ? (hour < 11 ? 'sun' : 'cloud') : 'moon';
    final icon = WidgetIcons.of(cfg.iconName == 'star' ? fallback : cfg.iconName);
    final temp = 18 + ((hour + cfg.city.hashCode).abs() % 12);
    final humid = 38 + (now.minute % 40);
    final city = cfg.city.isEmpty ? 'Local' : cfg.city;

    final gradients = cfg.backgroundMode == 'gradient' || cfg.style == GlassStyle.gradient
        ? null
        : switch (template.previewType) {
            'wxTemp' => const [Color(0xFF6EB1FF), Color(0xFFB8E0FF)],
            'wxCity' => const [Color(0xFF8A6BFF), Color(0xFF5C4AD0)],
            'wxHumid' => const [Color(0xFFE8F6FF), Color(0xFFD6F0E8)],
            _ => null,
          };

    return PreviewShell(
      config: cfg,
      gradient: gradients,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: template.previewType == 'wxHumid'
            ? SizedBox(
                width: 220,
                child: Row(
                  children: [
                    Icon(icon, color: cfg.textColor, size: 28),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(city, style: TextStyle(color: cfg.textColor, fontWeight: FontWeight.w800, fontSize: 14)),
                        Text('$humid% air  ·  $temp°', style: TextStyle(color: cfg.textColor.withValues(alpha: 0.7), fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: cfg.textColor, size: 28),
                  const SizedBox(height: 4),
                  Text('$temp°', style: TextStyle(color: cfg.textColor, fontSize: 28, fontWeight: FontWeight.w700, height: 1)),
                  Text(city, style: TextStyle(color: cfg.textColor.withValues(alpha: 0.8), fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
      ),
    );
  }
}
