import 'package:flutter_test/flutter_test.dart';
import 'package:lustre/data/catalog.dart';
import 'package:lustre/models/models.dart';

void main() {
  test('catalog contains 25 original widgets', () {
    expect(WidgetCatalog.items.length, 25);
    expect(WidgetCatalog.items.map((e) => e.id).toSet().length, 25);
    expect(WidgetCatalog.search('clock').every((e) => e.category == WidgetCategory.clock), isTrue);
    expect(WidgetCatalog.search('battery').isNotEmpty, isTrue);
  });
}
