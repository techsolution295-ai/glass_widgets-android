import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../models/widget_template.dart';
import 'battery_widget_preview.dart';
import 'calendar_widget_preview.dart';
import 'clock_widget_preview.dart';
import 'music_widget_preview.dart';
import 'photo_widget_preview.dart';
import 'quote_widget_preview.dart';
import 'system_widget_preview.dart';
import 'weather_widget_preview.dart';

class WidgetPreviewRenderer extends StatelessWidget {
  const WidgetPreviewRenderer({
    super.key,
    required this.template,
    this.customization,
    this.photoPath,
    this.batteryPercent,
    this.charging = false,
  });

  final WidgetTemplate template;
  final GlassConfig? customization;
  final String? photoPath;
  final int? batteryPercent;
  final bool charging;

  @override
  Widget build(BuildContext context) {
    final live = template.copyWith(configuration: customization ?? template.configuration);
    final child = switch (live.category) {
      'Photo' => PhotoWidgetPreview(template: live, photoPath: photoPath),
      'Calendar' => CalendarWidgetPreview(template: live),
      'Battery' => BatteryWidgetPreview(
          template: live,
          percent: batteryPercent,
          charging: charging,
        ),
      'Clock' => ClockWidgetPreview(template: live),
      'Weather' => WeatherWidgetPreview(template: live),
      'Quotes' => QuoteWidgetPreview(template: live),
      'Music' => MusicWidgetPreview(template: live),
      _ => SystemWidgetPreview(template: live),
    };
    return RepaintBoundary(child: child);
  }
}

class TemplatePreview extends StatelessWidget {
  const TemplatePreview({super.key, required this.template, this.photoPath});

  final WidgetTemplate template;
  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    return WidgetPreviewRenderer(template: template, photoPath: photoPath);
  }
}
