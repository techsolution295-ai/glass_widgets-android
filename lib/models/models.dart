import 'package:flutter/material.dart';

enum WidgetCategory {
  clock,
  battery,
  calendar,
  photo,
  quotes,
  compass,
  music,
  shortcuts,
}

extension WidgetCategoryX on WidgetCategory {
  String get label => switch (this) {
        WidgetCategory.clock => 'Clock',
        WidgetCategory.battery => 'Battery',
        WidgetCategory.calendar => 'Calendar',
        WidgetCategory.photo => 'Photo',
        WidgetCategory.quotes => 'Quotes',
        WidgetCategory.compass => 'Compass',
        WidgetCategory.music => 'Music',
        WidgetCategory.shortcuts => 'Shortcuts',
      };

  IconData get icon => switch (this) {
        WidgetCategory.clock => Icons.schedule_rounded,
        WidgetCategory.battery => Icons.battery_charging_full_rounded,
        WidgetCategory.calendar => Icons.calendar_month_rounded,
        WidgetCategory.photo => Icons.photo_rounded,
        WidgetCategory.quotes => Icons.format_quote_rounded,
        WidgetCategory.compass => Icons.explore_rounded,
        WidgetCategory.music => Icons.music_note_rounded,
        WidgetCategory.shortcuts => Icons.apps_rounded,
      };
}

enum GlassStyle {
  clear,
  frosted,
  dark,
  light,
  black,
  white,
  gradient,
  minimal,
}

extension GlassStyleX on GlassStyle {
  String get label => switch (this) {
        GlassStyle.clear => 'Clear Glass',
        GlassStyle.frosted => 'Frosted Glass',
        GlassStyle.dark => 'Dark Glass',
        GlassStyle.light => 'Light Glass',
        GlassStyle.black => 'Black Glass',
        GlassStyle.white => 'White Glass',
        GlassStyle.gradient => 'Gradient Glass',
        GlassStyle.minimal => 'Minimal Glass',
      };

  String get id => name;
}

class GlassConfig {
  const GlassConfig({
    this.style = GlassStyle.frosted,
    this.glassColor = const Color(0xFFFFFFFF),
    this.transparency = 0.72,
    this.backgroundOpacity = 0.18,
    this.textColor = const Color(0xFFFFFFFF),
    this.showBorder = true,
    this.borderRadius = 28,
    this.shadow = 0.35,
    this.fontSize = 18,
    this.alignment = TextAlign.center,
    this.darkAppearance = true,
    this.look = 'glass',
    this.time24 = true,
    this.sizeKey = 'm',
    this.city = 'Local',
    this.cityTz = '',
    this.accentColor = const Color(0xFF7B5CFF),
    this.secondaryColor = const Color(0xFF8EC5FF),
    this.iconName = 'star',
    this.fontStyle = 'normal',
    this.showSeconds = false,
    this.showDate = true,
    this.showPercent = true,
    this.showCharging = true,
    this.backgroundMode = 'solid',
    this.gradientEnd = const Color(0xFF7EE0D6),
    this.overlayColor = const Color(0x00000000),
    this.dateFormat = 'EEE d MMM',
    this.frameStyle = 'rounded',
    this.photoAlignment = 'center',
    this.gradientDirection = 'tlbr',
    this.selectedTheme = '',
    this.selectedLayout = '',
    this.showMonth = true,
    this.showWeekday = true,
  });

  final GlassStyle style;
  final Color glassColor;
  final double transparency;
  final double backgroundOpacity;
  final Color textColor;
  final bool showBorder;
  final double borderRadius;
  final double shadow;
  final double fontSize;
  final TextAlign alignment;
  final bool darkAppearance;
  final String look;
  final bool time24;
  final String sizeKey;
  final String city;
  final String cityTz;
  final Color accentColor;
  final Color secondaryColor;
  final String iconName;
  final String fontStyle;
  final bool showSeconds;
  final bool showDate;
  final bool showPercent;
  final bool showCharging;
  final String backgroundMode;
  final Color gradientEnd;
  final Color overlayColor;
  final String dateFormat;
  final String frameStyle;
  final String photoAlignment;
  final String gradientDirection;
  final String selectedTheme;
  final String selectedLayout;
  final bool showMonth;
  final bool showWeekday;

  GlassConfig copyWith({
    GlassStyle? style,
    Color? glassColor,
    double? transparency,
    double? backgroundOpacity,
    Color? textColor,
    bool? showBorder,
    double? borderRadius,
    double? shadow,
    double? fontSize,
    TextAlign? alignment,
    bool? darkAppearance,
    String? look,
    bool? time24,
    String? sizeKey,
    String? city,
    String? cityTz,
    Color? accentColor,
    Color? secondaryColor,
    String? iconName,
    String? fontStyle,
    bool? showSeconds,
    bool? showDate,
    bool? showPercent,
    bool? showCharging,
    String? backgroundMode,
    Color? gradientEnd,
    Color? overlayColor,
    String? dateFormat,
    String? frameStyle,
    String? photoAlignment,
    String? gradientDirection,
    String? selectedTheme,
    String? selectedLayout,
    bool? showMonth,
    bool? showWeekday,
  }) {
    return GlassConfig(
      style: style ?? this.style,
      glassColor: glassColor ?? this.glassColor,
      transparency: transparency ?? this.transparency,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      textColor: textColor ?? this.textColor,
      showBorder: showBorder ?? this.showBorder,
      borderRadius: borderRadius ?? this.borderRadius,
      shadow: shadow ?? this.shadow,
      fontSize: fontSize ?? this.fontSize,
      alignment: alignment ?? this.alignment,
      darkAppearance: darkAppearance ?? this.darkAppearance,
      look: look ?? this.look,
      time24: time24 ?? this.time24,
      sizeKey: sizeKey ?? this.sizeKey,
      city: city ?? this.city,
      cityTz: cityTz ?? this.cityTz,
      accentColor: accentColor ?? this.accentColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      iconName: iconName ?? this.iconName,
      fontStyle: fontStyle ?? this.fontStyle,
      showSeconds: showSeconds ?? this.showSeconds,
      showDate: showDate ?? this.showDate,
      showPercent: showPercent ?? this.showPercent,
      showCharging: showCharging ?? this.showCharging,
      backgroundMode: backgroundMode ?? this.backgroundMode,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      overlayColor: overlayColor ?? this.overlayColor,
      dateFormat: dateFormat ?? this.dateFormat,
      frameStyle: frameStyle ?? this.frameStyle,
      photoAlignment: photoAlignment ?? this.photoAlignment,
      gradientDirection: gradientDirection ?? this.gradientDirection,
      selectedTheme: selectedTheme ?? this.selectedTheme,
      selectedLayout: selectedLayout ?? this.selectedLayout,
      showMonth: showMonth ?? this.showMonth,
      showWeekday: showWeekday ?? this.showWeekday,
    );
  }

  Map<String, dynamic> toJson() => {
        'style': style.name,
        'glassColor': glassColor.toARGB32(),
        'transparency': transparency,
        'backgroundOpacity': backgroundOpacity,
        'textColor': textColor.toARGB32(),
        'showBorder': showBorder,
        'borderRadius': borderRadius,
        'shadow': shadow,
        'fontSize': fontSize,
        'alignment': alignment.name,
        'darkAppearance': darkAppearance,
        'look': look,
        'time24': time24,
        'sizeKey': sizeKey,
        'city': city,
        'cityTz': cityTz,
        'accentColor': accentColor.toARGB32(),
        'secondaryColor': secondaryColor.toARGB32(),
        'iconName': iconName,
        'fontStyle': fontStyle,
        'showSeconds': showSeconds,
        'showDate': showDate,
        'showPercent': showPercent,
        'showCharging': showCharging,
        'backgroundMode': backgroundMode,
        'gradientEnd': gradientEnd.toARGB32(),
        'overlayColor': overlayColor.toARGB32(),
        'dateFormat': dateFormat,
        'frameStyle': frameStyle,
        'photoAlignment': photoAlignment,
        'gradientDirection': gradientDirection,
        'selectedTheme': selectedTheme,
        'selectedLayout': selectedLayout,
        'showMonth': showMonth,
        'showWeekday': showWeekday,
      };

  factory GlassConfig.fromJson(Map<String, dynamic> json) {
    return GlassConfig(
      style: GlassStyle.values.firstWhere(
        (s) => s.name == json['style'],
        orElse: () => GlassStyle.frosted,
      ),
      glassColor: Color(json['glassColor'] as int? ?? 0xFFFFFFFF),
      transparency: (json['transparency'] as num?)?.toDouble() ?? 0.72,
      backgroundOpacity: (json['backgroundOpacity'] as num?)?.toDouble() ?? 0.18,
      textColor: Color(json['textColor'] as int? ?? 0xFFFFFFFF),
      showBorder: json['showBorder'] as bool? ?? true,
      borderRadius: (json['borderRadius'] as num?)?.toDouble() ?? 28,
      shadow: (json['shadow'] as num?)?.toDouble() ?? 0.35,
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18,
      alignment: TextAlign.values.firstWhere(
        (a) => a.name == json['alignment'],
        orElse: () => TextAlign.center,
      ),
      darkAppearance: json['darkAppearance'] as bool? ?? true,
      look: json['look'] as String? ?? 'glass',
      time24: json['time24'] as bool? ?? true,
      sizeKey: json['sizeKey'] as String? ?? 'm',
      city: json['city'] as String? ?? 'Local',
      cityTz: json['cityTz'] as String? ?? '',
      accentColor: Color(json['accentColor'] as int? ?? 0xFF7B5CFF),
      secondaryColor: Color(json['secondaryColor'] as int? ?? 0xFF8EC5FF),
      iconName: json['iconName'] as String? ?? 'star',
      fontStyle: json['fontStyle'] as String? ?? 'normal',
      showSeconds: json['showSeconds'] as bool? ?? false,
      showDate: json['showDate'] as bool? ?? true,
      showPercent: json['showPercent'] as bool? ?? true,
      showCharging: json['showCharging'] as bool? ?? true,
      backgroundMode: json['backgroundMode'] as String? ?? 'solid',
      gradientEnd: Color(json['gradientEnd'] as int? ?? 0xFF7EE0D6),
      overlayColor: Color(json['overlayColor'] as int? ?? 0x00000000),
      dateFormat: json['dateFormat'] as String? ?? 'EEE d MMM',
      frameStyle: json['frameStyle'] as String? ?? 'rounded',
      photoAlignment: json['photoAlignment'] as String? ?? 'center',
      gradientDirection: json['gradientDirection'] as String? ?? 'tlbr',
      selectedTheme: json['selectedTheme'] as String? ?? '',
      selectedLayout: json['selectedLayout'] as String? ?? '',
      showMonth: json['showMonth'] as bool? ?? true,
      showWeekday: json['showWeekday'] as bool? ?? true,
    );
  }

  static GlassConfig forStyle(GlassStyle style) {
    return switch (style) {
      GlassStyle.clear => const GlassConfig(
          style: GlassStyle.clear,
          backgroundOpacity: 0.08,
          transparency: 0.88,
          shadow: 0.12,
        ),
      GlassStyle.frosted => const GlassConfig(
          style: GlassStyle.frosted,
          backgroundOpacity: 0.22,
          transparency: 0.64,
        ),
      GlassStyle.dark => const GlassConfig(
          style: GlassStyle.dark,
          glassColor: Color(0xFF9EB2C8),
          backgroundOpacity: 0.42,
          transparency: 0.45,
          textColor: Color(0xFFF8FAFC),
        ),
      GlassStyle.light => const GlassConfig(
          style: GlassStyle.light,
          glassColor: Color(0xFFFFFFFF),
          backgroundOpacity: 0.55,
          transparency: 0.4,
          textColor: Color(0xFF0F172A),
          darkAppearance: false,
        ),
      GlassStyle.black => const GlassConfig(
          style: GlassStyle.black,
          glassColor: Color(0xFF000000),
          backgroundOpacity: 0.62,
          transparency: 0.28,
          textColor: Color(0xFFF8FAFC),
        ),
      GlassStyle.white => const GlassConfig(
          style: GlassStyle.white,
          glassColor: Color(0xFFFFFFFF),
          backgroundOpacity: 0.78,
          transparency: 0.22,
          textColor: Color(0xFF111827),
          darkAppearance: false,
        ),
      GlassStyle.gradient => const GlassConfig(
          style: GlassStyle.gradient,
          glassColor: Color(0xFFB8A4FF),
          backgroundOpacity: 0.28,
          transparency: 0.55,
        ),
      GlassStyle.minimal => const GlassConfig(
          style: GlassStyle.minimal,
          backgroundOpacity: 0.12,
          transparency: 0.82,
          showBorder: false,
          shadow: 0.08,
          borderRadius: 20,
        ),
    };
  }
}

class WidgetItem {
  const WidgetItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.sizes,
    required this.featured,
    required this.popular,
    required this.isNew,
    this.defaultStyle = GlassStyle.frosted,
  });

  final String id;
  final String name;
  final WidgetCategory category;
  final String description;
  final List<String> sizes;
  final bool featured;
  final bool popular;
  final bool isNew;
  final GlassStyle defaultStyle;
}

class WallpaperItem {
  const WallpaperItem({
    required this.id,
    required this.name,
    required this.category,
    required this.colors,
    this.assetPath,
    this.style = WallpaperStyle.gradient,
  });

  final String id;
  final String name;
  final String category;
  final List<Color> colors;
  final String? assetPath;
  final WallpaperStyle style;

  bool get hasAsset => assetPath != null;
}

enum WallpaperStyle {
  gradient,
  texture,
  nature,
  aesthetic,
  image,
}

class InstalledApp {
  const InstalledApp({
    required this.packageName,
    required this.label,
    this.activity,
    this.iconBytes,
  });

  final String packageName;
  final String label;
  final String? activity;
  final List<int>? iconBytes;
}

class BatteryInfo {
  const BatteryInfo({
    required this.percent,
    required this.charging,
    required this.statusLabel,
  });

  final int percent;
  final bool charging;
  final String statusLabel;
}

class CalendarEvent {
  const CalendarEvent({
    required this.title,
    required this.whenLabel,
  });

  final String title;
  final String whenLabel;
}

class Quote {
  const Quote({
    required this.text,
    required this.author,
    required this.collection,
  });

  final String text;
  final String author;
  final String collection;
}
