import 'dart:convert';
import 'dart:io';

import 'package:lustre/data/online_catalog.dart';

/// Regenerates content/catalog.json from the built-in seed.
/// Run: dart run tool/export_catalog.dart
void main() {
  final catalog = OnlineCatalogSeed.build();
  final json = const JsonEncoder.withIndent('  ').convert(catalog.toJson());
  File('content/catalog.json').writeAsStringSync('$json\n');
  stdout.writeln('Wrote content/catalog.json (${catalog.items.length} items)');
}
