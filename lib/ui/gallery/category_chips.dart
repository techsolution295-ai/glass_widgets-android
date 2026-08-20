import 'package:flutter/material.dart';

import '../../models/content_models.dart';
import 'gallery_theme.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  final List<ContentCategory> categories;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final on = cat.label == selected || cat.id == selected.toLowerCase();
          return GestureDetector(
            onTap: () => onSelect(cat.label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: on ? GalleryColors.accent : GalleryColors.chip,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  if (cat.label != 'All') ...[
                    Icon(_iconFor(cat), size: 16, color: on ? Colors.white : GalleryColors.text),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    cat.label,
                    style: TextStyle(
                      color: on ? Colors.white : GalleryColors.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _iconFor(ContentCategory cat) {
    final key = (cat.icon ?? cat.id).toLowerCase();
    return switch (key) {
      'all' => Icons.apps_rounded,
      'bear' || 'cute' => Icons.pets_rounded,
      'palette' || 'aesthetic' => Icons.palette_rounded,
      'phone' || 'elegant' => Icons.smartphone_rounded,
      'spark' || 'live' => Icons.auto_awesome_rounded,
      'star' || 'classic' => Icons.star_rounded,
      'clock' => Icons.schedule_rounded,
      'sun' || 'weather' => Icons.wb_sunny_rounded,
      'leaf' || 'life' => Icons.spa_rounded,
      'image' || 'wallpaper' => Icons.image_outlined,
      'moon' || 'dark' => Icons.nights_stay_rounded,
      'minus' || 'minimal' => Icons.horizontal_rule_rounded,
      _ => Icons.circle_outlined,
    };
  }
}
