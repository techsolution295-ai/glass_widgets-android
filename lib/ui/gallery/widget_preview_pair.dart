import 'package:flutter/material.dart';

import '../../data/catalog.dart';
import '../../models/content_models.dart';
import '../../models/models.dart';
import '../../ui/motion.dart';
import '../widget_preview.dart';
import 'network_thumb.dart';
import 'widget_faces.dart';

/// Screenshot-style widget row: same-height square + wide preview of one design.
class WidgetPreviewPair extends StatelessWidget {
  const WidgetPreviewPair({super.key, required this.item, required this.onTap});

  final ContentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: PressScale(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 2.22,
          child: Row(
            children: [
              Expanded(
                flex: 40,
                child: _Tile(url: item.gridImage, item: item),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 60,
                child: _Tile(url: item.wideThumbnail ?? item.gridImage, item: item),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.url, required this.item});

  final String url;
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    final gif = item.live || item.category.toLowerCase() == 'gif';
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkThumb(url: url, memCacheWidth: 800),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0x33000000)],
              ),
            ),
          ),
          if (item.widgetId != null)
            Positioned.fill(child: _LiveFace(item: item)),
          if (gif)
            const Positioned(
              left: 8,
              top: 8,
              child: _GifBadge(),
            ),
        ],
      ),
    );
  }
}

class _LiveFace extends StatelessWidget {
  const _LiveFace({required this.item});

  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    final id = item.widgetId;
    if (id == null) return const SizedBox.shrink();
    late final WidgetItem widgetItem;
    try {
      widgetItem = WidgetCatalog.byId(id);
    } catch (_) {
      return const SizedBox.shrink();
    }
    final config = StudioLook.forItem(
      widgetItem,
      GlassConfig.forStyle(widgetItem.defaultStyle).copyWith(
        backgroundOpacity: 0.94,
        sizeKey: 's',
        fontSize: 13,
        time24: true,
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(10),
      child: IgnorePointer(
        child: config.look == 'led' && widgetItem.category == WidgetCategory.clock
            ? LedClockFace(config: config)
            : WidgetPreview(item: widgetItem, config: config, compact: true),
      ),
    );
  }
}

class _GifBadge extends StatelessWidget {
  const _GifBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(8)),
      child: const Text('GIF', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
    );
  }
}
