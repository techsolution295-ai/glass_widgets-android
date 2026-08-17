import 'package:flutter/material.dart';

class LustreColors {
  static const ink = Color(0xFF070A10);
  static const inkSoft = Color(0xFF10151F);
  static const mist = Color(0xFFF4F7FB);
  static const paper = Color(0xFFEEF2F7);
  static const aqua = Color(0xFF7EE0D6);
  static const lilac = Color(0xFFB8A4FF);
  static const rose = Color(0xFFFF9BB3);
  static const sky = Color(0xFF8EC5FF);
  static const sand = Color(0xFFE8D5A3);

  static const accents = [aqua, lilac, rose, sky, sand];
}

class AppTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: LustreColors.aqua,
      secondary: LustreColors.lilac,
      surface: LustreColors.inkSoft,
      onSurface: Color(0xFFF8FAFC),
    );
    return _base(scheme, brightness: Brightness.dark);
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: Color(0xFF0F766E),
      secondary: Color(0xFF6D5BD0),
      surface: LustreColors.paper,
      onSurface: Color(0xFF0F172A),
    );
    return _base(scheme, brightness: Brightness.light);
  }

  static ThemeData _base(ColorScheme scheme, {required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? LustreColors.ink : LustreColors.mist,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          color: scheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            letterSpacing: 0.1,
          );
        }),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      textTheme: _textTheme(scheme.onSurface),
    );
  }

  static TextTheme _textTheme(Color color) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 44,
        fontWeight: FontWeight.w600,
        letterSpacing: -1.4,
        height: 1.05,
        color: color,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
        color: color,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: color,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.4, color: color),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.4,
        color: color.withValues(alpha: 0.78),
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: color,
      ),
    );
  }
}
