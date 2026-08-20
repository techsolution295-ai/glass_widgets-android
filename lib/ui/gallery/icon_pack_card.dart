import 'package:flutter/material.dart';

import '../../models/content_models.dart';
import '../../state/app_controller.dart';
import '../../ui/motion.dart';
import 'gallery_theme.dart';
import 'geometric_icons.dart';
import 'network_thumb.dart';
import 'styled_app_icon.dart';

class IconPackCard extends StatelessWidget {
  const IconPackCard({super.key, required this.item, required this.onTap});

  final ContentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 136,
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        padding: const EdgeInsets.fromLTRB(12, 14, 10, 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F2F5),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Expanded(child: IconPackPreview(item: item)),
            const SizedBox(width: 8),
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(color: Color(0xFFE7EEF8), shape: BoxShape.circle),
              child: const Icon(Icons.chevron_right_rounded, color: Color(0xFF5B8CFF), size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

class IconPackPreview extends StatelessWidget {
  const IconPackPreview({super.key, required this.item});

  final ContentItem item;

  static IconTileStyle styleFor(ContentItem item) {
    final cat = item.category.toLowerCase();
    if (item.previewMode == 'emoji') return IconTileStyle.clay;
    if (cat.contains('neon')) return IconTileStyle.neon;
    if (cat.contains('minimal')) return IconTileStyle.outline;
    if (cat.contains('dark')) return IconTileStyle.dark;
    if (cat.contains('pastel')) return IconTileStyle.pastel;
    if (cat.contains('3d')) return IconTileStyle.clay;
    return IconTileStyle.filled;
  }

  @override
  Widget build(BuildContext context) {
    final style = styleFor(item);
    if (item.previewMode == 'emoji') {
      final icons = item.icons.take(10).toList();
      final tiles = _emojiTiles(item.category);
      return _TwoByFive(
        count: icons.length,
        builder: (i) => DecoratedBox(
          decoration: BoxDecoration(
            color: tiles[i % tiles.length],
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: NetworkThumb(url: icons[i], memCacheWidth: 128, memCacheHeight: 128),
          ),
        ),
      );
    }

    final glyphs = item.glyphs.isEmpty
        ? const ['clock', 'camera', 'music', 'mail', 'calendar', 'cloud', 'gear', 'heart', 'star', 'phone']
        : item.glyphs;
    final apps = AppScope.maybeOf(context)?.installedApps ?? const [];
    return _TwoByFive(
      count: glyphs.take(10).length,
      builder: (i) => StyledAppIcon(
        app: i < apps.length ? apps[i] : null,
        color: _parse(item.swatches, i),
        style: style,
        fallbackGlyph: glyphs[i],
      ),
    );
  }

  List<Color> _emojiTiles(String category) {
    final key = category.toLowerCase();
    if (key.contains('cute') || key.contains('pastel')) {
      return const [Color(0xFFF3D5B5), Color(0xFFFFE0EC), Color(0xFFFFF0D6), Color(0xFFE4F5D9), Color(0xFFE6D9FF)];
    }
    if (key.contains('nature')) {
      return const [Color(0xFFE4F5D9), Color(0xFFD6F0E8), Color(0xFFFFF4D6), Color(0xFFD9ECFF), Color(0xFFEFE6D6)];
    }
    if (key.contains('dark')) {
      return const [Color(0xFF3D2B1F), Color(0xFF4A3728), Color(0xFF2C1810), Color(0xFF5C4033), Color(0xFF3D2B1F)];
    }
    return const [Color(0xFFFFE8CC), Color(0xFFE8F0FF), Color(0xFFFFE0F0), Color(0xFFE8FFE8), Color(0xFFFFF6D6)];
  }

  Color _parse(List<String> swatches, int i) {
    if (swatches.isEmpty) return GalleryColors.accent;
    final raw = swatches[i % swatches.length].replaceAll('#', '');
    if (raw.length != 6) return GalleryColors.accent;
    return Color(int.parse('FF$raw', radix: 16));
  }
}

class _TwoByFive extends StatelessWidget {
  const _TwoByFive({required this.count, required this.builder});

  final int count;
  final Widget Function(int index) builder;

  @override
  Widget build(BuildContext context) {
    final first = count.clamp(0, 5);
    final second = (count - 5).clamp(0, 5);
    return Column(
      children: [
        Expanded(child: _row(0, first)),
        const SizedBox(height: 8),
        Expanded(child: _row(5, second)),
      ],
    );
  }

  Widget _row(int start, int length) {
    return Row(
      children: [
        for (var i = 0; i < 5; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: i < length ? builder(start + i) : const SizedBox.expand()),
        ],
      ],
    );
  }
}
