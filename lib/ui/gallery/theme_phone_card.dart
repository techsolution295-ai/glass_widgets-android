import 'package:flutter/material.dart';

import '../../models/content_models.dart';
import 'phone_home_preview.dart';

class ThemePhoneCard extends StatelessWidget {
  const ThemePhoneCard({super.key, required this.item, required this.onTap});

  final ContentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: PhoneHomePreview(item: item),
      ),
    );
  }
}
