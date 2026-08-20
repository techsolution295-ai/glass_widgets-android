import 'package:flutter/material.dart';

import '../../models/models.dart';

class ColorPresets {
  ColorPresets._();

  static const all = <(String, Color)>[
    ('Purple', Color(0xFF7B5CFF)),
    ('Blue', Color(0xFF3D8BFF)),
    ('Green', Color(0xFF2BB673)),
    ('Orange', Color(0xFFFF8A3D)),
    ('Red', Color(0xFFE5484D)),
    ('Pink', Color(0xFFFF5A8A)),
    ('Black', Color(0xFF14141A)),
    ('White', Color(0xFFFFFFFF)),
    ('Teal', Color(0xFF14B8A6)),
    ('Yellow', Color(0xFFF5C518)),
  ];
}

class WidgetIcons {
  WidgetIcons._();

  static const all = <(String, IconData)>[
    ('home', Icons.home_rounded),
    ('star', Icons.star_rounded),
    ('heart', Icons.favorite_rounded),
    ('camera', Icons.photo_camera_rounded),
    ('battery', Icons.battery_charging_full_rounded),
    ('cloud', Icons.cloud_rounded),
    ('sun', Icons.wb_sunny_rounded),
    ('moon', Icons.nights_stay_rounded),
    ('calendar', Icons.calendar_month_rounded),
    ('clock', Icons.schedule_rounded),
    ('music', Icons.music_note_rounded),
    ('weather', Icons.wb_cloudy_rounded),
    ('user', Icons.person_rounded),
    ('location', Icons.location_on_rounded),
    ('bell', Icons.notifications_rounded),
    ('check', Icons.check_circle_rounded),
    ('plus', Icons.add_circle_rounded),
    ('settings', Icons.settings_rounded),
  ];

  static IconData of(String name) {
    for (final entry in all) {
      if (entry.$1 == name) return entry.$2;
    }
    return Icons.star_rounded;
  }
}

class WidgetFonts {
  WidgetFonts._();

  static const styles = <(String, String)>[
    ('normal', 'Normal'),
    ('bold', 'Bold'),
    ('light', 'Light'),
    ('mono', 'Monospace'),
    ('digital', 'Digital'),
  ];

  static TextStyle apply(
    GlassConfig config, {
    required Color color,
    required double fontSize,
    FontWeight? weight,
    double? height,
    double? letterSpacing,
  }) {
    final family = switch (config.fontStyle) {
      'mono' || 'digital' => 'monospace',
      _ => null,
    };
    final resolvedWeight = weight ??
        switch (config.fontStyle) {
          'bold' || 'digital' => FontWeight.w800,
          'light' => FontWeight.w300,
          _ => FontWeight.w600,
        };
    return TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: resolvedWeight,
      fontFamily: family,
      height: height,
      letterSpacing: letterSpacing ?? (config.fontStyle == 'digital' ? 1.2 : null),
      fontFeatures: config.fontStyle == 'digital' || config.fontStyle == 'mono'
          ? const [FontFeature.tabularFigures()]
          : null,
    );
  }
}

class TemplateThemes {
  TemplateThemes._();

  static List<(String, String, GlassConfig Function(GlassConfig))> forCategory(String category) {
    return switch (category) {
      'Clock' => [
          ('neon', 'Neon', (c) => c.copyWith(selectedTheme: 'neon', backgroundMode: 'solid', glassColor: const Color(0xFF090910), textColor: const Color(0xFF39FF14), accentColor: const Color(0xFF39FF14), secondaryColor: const Color(0xFF7EE0D6), look: 'led', darkAppearance: true, showBorder: false, backgroundOpacity: 1)),
          ('minimal', 'Minimal', (c) => c.copyWith(selectedTheme: 'minimal', backgroundMode: 'solid', glassColor: const Color(0xFFFFFFFF), textColor: const Color(0xFF14141A), accentColor: const Color(0xFF14141A), look: 'glass', darkAppearance: false, showBorder: false, backgroundOpacity: 1)),
          ('glass', 'Glass', (c) => c.copyWith(selectedTheme: 'glass', backgroundMode: 'gradient', glassColor: const Color(0xFF7B5CFF), gradientEnd: const Color(0xFF7EE0D6), textColor: const Color(0xFFFFFFFF), accentColor: const Color(0xFFB8A4FF), look: 'glass', darkAppearance: true, backgroundOpacity: 0.88)),
          ('sunset', 'Sunset', (c) => c.copyWith(selectedTheme: 'sunset', backgroundMode: 'gradient', glassColor: const Color(0xFFFF8A3D), gradientEnd: const Color(0xFFFF5A8A), textColor: const Color(0xFFFFFFFF), accentColor: const Color(0xFFFFE4C9), look: 'glass', backgroundOpacity: 1)),
        ],
      'Calendar' => [
          ('blue', 'Blue', (c) => c.copyWith(selectedTheme: 'blue', backgroundMode: 'solid', glassColor: const Color(0xFF3D8BFF), textColor: const Color(0xFFFFFFFF), accentColor: const Color(0xFF8EC5FF), backgroundOpacity: 1)),
          ('dark', 'Dark', (c) => c.copyWith(selectedTheme: 'dark', backgroundMode: 'solid', glassColor: const Color(0xFF14141A), textColor: const Color(0xFFFFFFFF), accentColor: const Color(0xFFE5484D), showBorder: false, backgroundOpacity: 1)),
          ('paper', 'Paper', (c) => c.copyWith(selectedTheme: 'paper', backgroundMode: 'solid', glassColor: const Color(0xFFFFFFFF), textColor: const Color(0xFF14141A), accentColor: const Color(0xFF7B5CFF), darkAppearance: false, backgroundOpacity: 1)),
          ('violet', 'Violet', (c) => c.copyWith(selectedTheme: 'violet', backgroundMode: 'gradient', glassColor: const Color(0xFF7B5CFF), gradientEnd: const Color(0xFF5C4AD0), textColor: const Color(0xFFFFFFFF), accentColor: const Color(0xFFB8A4FF), backgroundOpacity: 1)),
        ],
      'Battery' => [
          ('green', 'Green', (c) => c.copyWith(selectedTheme: 'green', glassColor: const Color(0xFF10261C), textColor: const Color(0xFF2BB673), accentColor: const Color(0xFF2BB673), backgroundOpacity: 1)),
          ('ring', 'Violet', (c) => c.copyWith(selectedTheme: 'ring', glassColor: const Color(0xFF1C1C22), textColor: const Color(0xFFFFFFFF), accentColor: const Color(0xFF7B5CFF), backgroundOpacity: 1)),
          ('light', 'Light', (c) => c.copyWith(selectedTheme: 'light', glassColor: const Color(0xFFFFFFFF), textColor: const Color(0xFF14141A), accentColor: const Color(0xFF3D8BFF), darkAppearance: false, backgroundOpacity: 1)),
        ],
      'Weather' => [
          ('sky', 'Sky', (c) => c.copyWith(selectedTheme: 'sky', backgroundMode: 'gradient', glassColor: const Color(0xFF6EB1FF), gradientEnd: const Color(0xFFB8E0FF), textColor: const Color(0xFF14325C), accentColor: const Color(0xFFFFF1B8), darkAppearance: false, backgroundOpacity: 1)),
          ('night', 'Night', (c) => c.copyWith(selectedTheme: 'night', backgroundMode: 'solid', glassColor: const Color(0xFF1A1540), textColor: const Color(0xFFEDE7FF), accentColor: const Color(0xFFB8A4FF), backgroundOpacity: 1)),
        ],
      'Photo' => [
          ('frame', 'Frame', (c) => c.copyWith(selectedTheme: 'frame', glassColor: const Color(0xFFFFFFFF), textColor: const Color(0xFF14141A), frameStyle: 'rounded', backgroundOpacity: 1, darkAppearance: false)),
          ('ink', 'Ink', (c) => c.copyWith(selectedTheme: 'ink', glassColor: const Color(0xFF14141A), textColor: const Color(0xFFFFFFFF), frameStyle: 'square', overlayColor: const Color(0x33000000), backgroundOpacity: 1)),
        ],
      _ => [
          ('glass', 'Glass', (c) => c.copyWith(selectedTheme: 'glass', backgroundMode: 'gradient', glassColor: const Color(0xFF7B5CFF), gradientEnd: const Color(0xFF7EE0D6), textColor: const Color(0xFFFFFFFF), backgroundOpacity: 0.9)),
          ('light', 'Light', (c) => c.copyWith(selectedTheme: 'light', backgroundMode: 'solid', glassColor: const Color(0xFFFFFFFF), textColor: const Color(0xFF14141A), darkAppearance: false, backgroundOpacity: 1)),
          ('dark', 'Dark', (c) => c.copyWith(selectedTheme: 'dark', backgroundMode: 'solid', glassColor: const Color(0xFF14141A), textColor: const Color(0xFFFFFFFF), showBorder: false, backgroundOpacity: 1)),
        ],
    };
  }
}

bool templateUsesIcon(String category, String previewType) {
  return category == 'Weather' ||
      category == 'Battery' ||
      category == 'Music' ||
      category == 'System' ||
      category == 'Custom' ||
      previewType.startsWith('sys') ||
      previewType.startsWith('custom');
}
