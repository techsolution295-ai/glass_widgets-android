import 'package:flutter/material.dart';

import '../models/models.dart';
import '../ui/gallery/gallery_theme.dart';
import 'gallery/widgets_gallery_screen.dart';

class WidgetsScreen extends StatelessWidget {
  const WidgetsScreen({super.key, this.initialCategory, this.standalone = false});

  final WidgetCategory? initialCategory;
  final bool standalone;

  static String? chipFor(WidgetCategory? category) {
    if (category == null) return null;
    return switch (category) {
      WidgetCategory.clock => 'Clock',
      WidgetCategory.battery => 'Battery',
      WidgetCategory.calendar => 'Calendar',
      WidgetCategory.photo => 'Photo',
      WidgetCategory.quotes => 'Quotes',
      WidgetCategory.music => 'Music',
      WidgetCategory.compass || WidgetCategory.shortcuts => 'System',
    };
  }

  @override
  Widget build(BuildContext context) {
    final gallery = WidgetsGalleryScreen(initialCategory: chipFor(initialCategory));
    if (!standalone) return gallery;
    return Scaffold(
      backgroundColor: GalleryColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, color: GalleryColors.text),
              ),
            ),
            Expanded(child: gallery),
          ],
        ),
      ),
    );
  }
}
