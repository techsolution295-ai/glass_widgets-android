import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'shimmer_box.dart';

class NetworkThumb extends StatelessWidget {
  const NetworkThumb({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.memCacheWidth = 480,
    this.memCacheHeight,
  });

  final String url;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final int memCacheWidth;
  final int? memCacheHeight;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const ShimmerBox();
    }

    final Widget image;
    if (url.startsWith('assets/')) {
      image = Image.asset(
        url,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: memCacheWidth,
        cacheHeight: memCacheHeight,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, sync) {
          if (sync || frame != null) return child;
          return const ColoredBox(color: Color(0xFFEDEEF2));
        },
        errorBuilder: (_, _, _) => const _ErrorArt(),
      );
    } else {
      image = CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        memCacheWidth: memCacheWidth,
        memCacheHeight: memCacheHeight,
        fadeInDuration: const Duration(milliseconds: 220),
        placeholder: (_, _) => const ShimmerBox(radius: 0),
        errorWidget: (_, _, _) => const _ErrorArt(),
      );
    }

    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }
}

class _ErrorArt extends StatelessWidget {
  const _ErrorArt();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFE9E9EE),
      child: Center(
        child: Icon(Icons.image_not_supported_outlined, color: Colors.black.withValues(alpha: 0.28)),
      ),
    );
  }
}
