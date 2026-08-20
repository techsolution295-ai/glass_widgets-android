import 'package:flutter/material.dart';

import '../../models/content_models.dart';
import 'network_thumb.dart';

class WidgetPairRow extends StatelessWidget {
  const WidgetPairRow({super.key, required this.item, required this.onTap});

  final ContentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: _Tile(url: item.gridImage, aspect: 1.05, radius: 16, onTap: onTap, live: item.live),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 6,
            child: _Tile(
              url: item.wideThumbnail ?? item.gridImage,
              aspect: 1.72,
              radius: 16,
              onTap: onTap,
              live: item.live,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.url,
    required this.aspect,
    required this.radius,
    required this.onTap,
    required this.live,
  });

  final String url;
  final double aspect;
  final double radius;
  final VoidCallback onTap;
  final bool live;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: aspect,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetworkThumb(url: url, memCacheWidth: 640),
              if (live)
                const Positioned(
                  left: 8,
                  top: 8,
                  child: _GifDot(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GifDot extends StatelessWidget {
  const _GifDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
      child: const Text('GIF', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
    );
  }
}
