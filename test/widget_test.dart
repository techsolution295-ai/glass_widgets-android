import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lustre/data/catalog.dart';
import 'package:lustre/data/online_catalog.dart';
import 'package:lustre/data/widget_templates.dart';
import 'package:lustre/models/content_models.dart';
import 'package:lustre/models/models.dart';
import 'package:lustre/models/widget_customization.dart';

void main() {
  test('catalog contains 25 original widgets', () {
    expect(WidgetCatalog.items.length, 25);
    expect(WidgetCatalog.items.map((e) => e.id).toSet().length, 25);
    expect(WidgetCatalog.search('clock').every((e) => e.category == WidgetCategory.clock), isTrue);
    expect(WidgetCatalog.search('battery').isNotEmpty, isTrue);
  });

  test('online seed has working metadata and unique ids', () {
    final catalog = OnlineCatalogSeed.build();
    expect(catalog.items.length, greaterThan(80));
    expect(catalog.items.map((e) => e.id).toSet().length, catalog.items.length);
    expect(catalog.ofType(ContentType.theme), isNotEmpty);
    expect(catalog.ofType(ContentType.wallpaper), isNotEmpty);
    expect(catalog.ofType(ContentType.icon), isNotEmpty);
    expect(catalog.ofType(ContentType.widget), isNotEmpty);
  });

  test('search matches title category and tags', () {
    final catalog = OnlineCatalogSeed.build();
    final pink = catalog.search('pink');
    expect(pink, isNotEmpty);
    expect(pink.any((e) => e.type == ContentType.theme), isTrue);
    expect(catalog.search('clock').any((e) => e.type == ContentType.widget), isTrue);
  });

  test('remote-style json roundtrip keeps items', () {
    final catalog = OnlineCatalogSeed.build();
    final parsed = ContentCatalog.fromJson(catalog.toJson());
    expect(parsed.items.length, catalog.items.length);
    expect(parsed.byId(catalog.items.first.id)?.title, catalog.items.first.title);
  });

  test('every photo item has a real https url', () {
    final catalog = OnlineCatalogSeed.build();
    for (final item in catalog.items) {
      if (item.previewMode == 'geometric') continue;
      expect(item.thumbnail.startsWith('https://') || item.icons.isNotEmpty, isTrue, reason: item.id);
    }
  });

  test('icon packs are apply-to-home content not gallery photos', () {
    final catalog = OnlineCatalogSeed.build();
    final icons = catalog.ofType(ContentType.icon);
    expect(icons, isNotEmpty);
    expect(icons.every((e) => e.type == ContentType.icon), isTrue);
  });

  test('local widget templates cover requested categories', () {
    expect(WidgetTemplates.all.length, greaterThanOrEqualTo(30));
    expect(WidgetTemplates.all.map((e) => e.id).toSet().length, WidgetTemplates.all.length);
    for (final cat in ['Photo', 'Calendar', 'Battery', 'Clock', 'Weather', 'Quotes', 'Music']) {
      expect(WidgetTemplates.byCategory(cat), isNotEmpty, reason: cat);
    }
    expect(WidgetTemplates.search('clock'), isNotEmpty);
    expect(WidgetTemplates.search('battery'), isNotEmpty);
  });

  test('widget customization roundtrips locally', () {
    final template = WidgetTemplates.all.first;
    final saved = WidgetCustomization.fromTemplate(template).copyWith(
      config: template.configuration.copyWith(
        accentColor: const Color(0xFF3D8BFF),
        showSeconds: true,
        backgroundMode: 'gradient',
      ),
    );
    final parsed = WidgetCustomization.fromJson(saved.toJson());
    expect(parsed.templateId, template.id);
    expect(parsed.config.accentColor.toARGB32(), const Color(0xFF3D8BFF).toARGB32());
    expect(parsed.config.showSeconds, isTrue);
    expect(parsed.toAndroidPayload()['templateId'], template.id);
    expect(GlassConfig.fromJson(parsed.config.toJson()).iconName, parsed.config.iconName);
  });
}
