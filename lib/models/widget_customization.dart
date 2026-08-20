import 'models.dart';
import 'widget_template.dart';

/// Saved local customization for a template. Shared with Android as JSON.
class WidgetCustomization {
  const WidgetCustomization({
    required this.id,
    required this.templateId,
    required this.widgetId,
    required this.name,
    required this.widgetType,
    required this.widgetSize,
    required this.config,
    this.selectedImage,
    this.slides = const [],
    this.shortcutPackage,
    required this.updatedAt,
  });

  final String id;
  final String templateId;
  final String widgetId;
  final String name;
  final String widgetType;
  final TemplateSize widgetSize;
  final GlassConfig config;
  final String? selectedImage;
  final List<String> slides;
  final String? shortcutPackage;
  final int updatedAt;

  WidgetTemplate toPreviewTemplate(WidgetTemplate base) {
    return base.copyWith(
      size: widgetSize,
      configuration: config.copyWith(sizeKey: widgetSize.key),
    );
  }

  Map<String, dynamic> toAndroidPayload() {
    return {
      ...config.toJson(),
      'templateId': templateId,
      'widgetId': widgetId,
      'widgetType': widgetType,
      'widgetSize': widgetSize.key,
      'photo': selectedImage,
      'slides': slides,
      'package': shortcutPackage,
    };
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'templateId': templateId,
        'widgetId': widgetId,
        'name': name,
        'widgetType': widgetType,
        'widgetSize': widgetSize.key,
        'config': config.toJson(),
        'selectedImage': selectedImage,
        'slides': slides,
        'shortcutPackage': shortcutPackage,
        'updatedAt': updatedAt,
      };

  factory WidgetCustomization.fromJson(Map<String, dynamic> json) {
    final sizeKey = json['widgetSize'] as String? ?? 'm';
    return WidgetCustomization(
      id: json['id'] as String? ?? '',
      templateId: json['templateId'] as String? ?? '',
      widgetId: json['widgetId'] as String? ?? '',
      name: json['name'] as String? ?? 'Widget',
      widgetType: json['widgetType'] as String? ?? 'Clock',
      widgetSize: switch (sizeKey) {
        's' => TemplateSize.small,
        'l' => TemplateSize.large,
        _ => TemplateSize.medium,
      },
      config: GlassConfig.fromJson(
        Map<String, dynamic>.from(json['config'] as Map? ?? json),
      ),
      selectedImage: json['selectedImage'] as String?,
      slides: (json['slides'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      shortcutPackage: json['shortcutPackage'] as String?,
      updatedAt: json['updatedAt'] as int? ?? 0,
    );
  }

  WidgetCustomization copyWith({
    String? name,
    String? widgetId,
    TemplateSize? widgetSize,
    GlassConfig? config,
    String? selectedImage,
    List<String>? slides,
    String? shortcutPackage,
    int? updatedAt,
    bool clearImage = false,
  }) {
    return WidgetCustomization(
      id: id,
      templateId: templateId,
      widgetId: widgetId ?? this.widgetId,
      name: name ?? this.name,
      widgetType: widgetType,
      widgetSize: widgetSize ?? this.widgetSize,
      config: config ?? this.config,
      selectedImage: clearImage ? null : (selectedImage ?? this.selectedImage),
      slides: slides ?? this.slides,
      shortcutPackage: shortcutPackage ?? this.shortcutPackage,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static WidgetCustomization fromTemplate(WidgetTemplate template) {
    return WidgetCustomization(
      id: 'w_${DateTime.now().millisecondsSinceEpoch}',
      templateId: template.id,
      widgetId: template.widgetId,
      name: template.name,
      widgetType: template.category,
      widgetSize: template.size,
      config: template.configuration,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
