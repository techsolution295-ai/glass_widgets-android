import 'package:flutter/material.dart';

import 'gallery_theme.dart';

class ContentStatusView extends StatelessWidget {
  const ContentStatusView({
    super.key,
    required this.message,
    required this.onRetry,
    this.icon = Icons.wifi_off_rounded,
  });

  final String message;
  final VoidCallback onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: GalleryColors.muted),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: GalleryColors.muted)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: GalleryColors.accent),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyGalleryView extends StatelessWidget {
  const EmptyGalleryView({super.key, this.message = 'Nothing in this category yet.'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(message, style: const TextStyle(color: GalleryColors.muted)),
    );
  }
}
