import 'package:flutter/material.dart';

import '../../models/content_models.dart';
import 'geometric_icons.dart';
import 'icon_pack_card.dart';

class PackStyle {
  PackStyle._();

  static IconTileStyle tileStyle(ContentItem item) => IconPackPreview.styleFor(item);

  static List<Color> palette(ContentItem item) {
    if (item.swatches.isNotEmpty) {
      return [
        for (final raw in item.swatches)
          Color(int.parse('FF${raw.replaceAll('#', '')}', radix: 16)),
      ];
    }
    final seed = item.id.hashCode;
    final key = item.category.toLowerCase();
    if (key.contains('pink') || key.contains('cute')) {
      return const [Color(0xFFFF8FB3), Color(0xFFFFC2D4), Color(0xFFFFD6E8), Color(0xFFE8A0BF)];
    }
    if (key.contains('dark') || key.contains('neon')) {
      return const [Color(0xFF3D2B5A), Color(0xFF1B1B22), Color(0xFF5B4B8A), Color(0xFF2A2A32)];
    }
    if (key.contains('nature')) {
      return const [Color(0xFF7CB798), Color(0xFFA8D5A2), Color(0xFF4F8F6A), Color(0xFFC5E1A5)];
    }
    if (key.contains('pastel')) {
      return const [Color(0xFFC9B6FF), Color(0xFFFFD6E8), Color(0xFFB8E0D2), Color(0xFFFFE5B4)];
    }
    const hues = [0xFF7B5CFF, 0xFFFF6B8A, 0xFF5B8CFF, 0xFFFFC857, 0xFF35C759, 0xFFAF52DE];
    return [for (var i = 0; i < 6; i++) Color(0xFF000000 | hues[(seed + i) % hues.length])];
  }

  static Color tileColor(ContentItem item, int index) {
    final colors = palette(item);
    return colors[index % colors.length];
  }
}
