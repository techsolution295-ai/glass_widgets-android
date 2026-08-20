import 'models.dart';

enum TemplateSize { small, medium, large }

extension TemplateSizeX on TemplateSize {
  String get key => switch (this) {
        TemplateSize.small => 's',
        TemplateSize.medium => 'm',
        TemplateSize.large => 'l',
      };

  String get label => switch (this) {
        TemplateSize.small => 'Small',
        TemplateSize.medium => 'Medium',
        TemplateSize.large => 'Large',
      };

  /// Visual ratio of the preview face inside a card.
  double get previewAspect => switch (this) {
        TemplateSize.small => 1.05,
        TemplateSize.medium => 1.85,
        TemplateSize.large => 1.12,
      };
}

class WidgetTemplate {
  const WidgetTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.size,
    required this.widgetId,
    required this.previewType,
    required this.configuration,
    this.featured = false,
    this.popular = false,
  });

  final String id;
  final String name;
  final String category;
  final TemplateSize size;
  final String widgetId;
  final String previewType;
  final GlassConfig configuration;
  final bool featured;
  final bool popular;

  bool get isClockLike => category == 'Clock' || category == 'Weather';

  WidgetTemplate copyWith({
    TemplateSize? size,
    GlassConfig? configuration,
  }) {
    return WidgetTemplate(
      id: id,
      name: name,
      category: category,
      size: size ?? this.size,
      widgetId: widgetId,
      previewType: previewType,
      configuration: configuration ?? this.configuration,
      featured: featured,
      popular: popular,
    );
  }
}
