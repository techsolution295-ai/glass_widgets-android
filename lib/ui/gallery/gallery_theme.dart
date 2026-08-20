import 'package:flutter/material.dart';

class GalleryColors {
  static const bg = Color(0xFFF4F5F7);
  static const card = Color(0xFFFFFFFF);
  static const chip = Color(0xFFEEEEF2);
  static const accent = Color(0xFF7B5CFF);
  static const accentSoft = Color(0xFFEDE7FF);
  static const text = Color(0xFF1C1C22);
  static const muted = Color(0xFF8B8B96);
  static const gem = Color(0xFFFFB020);
  static const live = Color(0xFF3D8BFF);
}

class GalleryText {
  static const title = TextStyle(
    color: GalleryColors.text,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  static const chip = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );
}

class GalleryScroll {
  static const bottom = 20.0;

  static const physics = AlwaysScrollableScrollPhysics(
    parent: ClampingScrollPhysics(),
  );
}
