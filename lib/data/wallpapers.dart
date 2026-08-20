import 'package:flutter/material.dart';

import '../models/models.dart';

class WallpaperCatalog {
  static const categories = [
    'Anime',
    'Nature',
    'Aesthetic',
    'Texture',
    'Dark Glass',
    'AMOLED',
    'Minimal',
  ];

  static const items = <WallpaperItem>[
    // Anime — character wallpapers
    WallpaperItem(
      id: 'ani_naruto_sage',
      name: 'Sage Mode',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_naruto_sage.png',
      colors: [Color(0xFF0A0A0A), Color(0xFFE8A020), Color(0xFFFFE08A)],
    ),
    WallpaperItem(
      id: 'ani_sasuke',
      name: 'Akatsuki Walk',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_sasuke_akatsuki.png',
      colors: [Color(0xFF1A1A1A), Color(0xFF8A1A1A), Color(0xFFC4C4C4)],
    ),
    WallpaperItem(
      id: 'ani_sukuna',
      name: 'Twilight Marks',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_sukuna_dusk.png',
      colors: [Color(0xFF2A1838), Color(0xFF7A6AB0), Color(0xFF4EC8C0)],
    ),
    WallpaperItem(
      id: 'ani_megumi',
      name: 'Crimson Guard',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_megumi.png',
      colors: [Color(0xFFF5F5F5), Color(0xFFC41E3A), Color(0xFF111111)],
    ),
    WallpaperItem(
      id: 'ani_gojo_void',
      name: 'Infinite Void',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_gojo_void.png',
      colors: [Color(0xFF0A0A12), Color(0xFFE8E8F0), Color(0xFFE07A30)],
    ),
    WallpaperItem(
      id: 'ani_gojo_eyes',
      name: 'Six Eyes',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_gojo_eyes.png',
      colors: [Color(0xFF061018), Color(0xFF1A3A80), Color(0xFF4EC8FF)],
    ),
    WallpaperItem(
      id: 'ani_itachi_crows',
      name: 'Crow Moon',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_itachi_crows.png',
      colors: [Color(0xFF1A0508), Color(0xFF8A1018), Color(0xFFF0F0F0)],
    ),
    WallpaperItem(
      id: 'ani_itachi',
      name: 'Sharingan',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_itachi_akatsuki.png',
      colors: [Color(0xFF120808), Color(0xFF8A1018), Color(0xFFE02020)],
    ),
    WallpaperItem(
      id: 'ani_violet',
      name: 'Violet Shinobi',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_violet_shinobi.png',
      colors: [Color(0xFF1A0A28), Color(0xFF7A40C8), Color(0xFF4A90E8)],
    ),

    // Anime — original scenes
    WallpaperItem(
      id: 'ani_rooftop',
      name: 'Rooftop Sunset',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_anime_rooftop.png',
      colors: [Color(0xFF2A1830), Color(0xFFE07A4A), Color(0xFFFFC4A8)],
    ),
    WallpaperItem(
      id: 'ani_neon',
      name: 'Neon Alley',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_anime_neon.png',
      colors: [Color(0xFF0A0D14), Color(0xFF2A1B4A), Color(0xFF7EE0D6)],
    ),
    WallpaperItem(
      id: 'ani_isles',
      name: 'Sky Isles',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_anime_sky_isles.png',
      colors: [Color(0xFF6BB7E8), Color(0xFFB8DFF5), Color(0xFFE8F4FF)],
    ),
    WallpaperItem(
      id: 'ani_bamboo',
      name: 'Moon Bamboo',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_anime_bamboo.png',
      colors: [Color(0xFF0B1A14), Color(0xFF1E3A2E), Color(0xFF8EC5FF)],
    ),
    WallpaperItem(
      id: 'ani_station',
      name: 'Sakura Platform',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_anime_station.png',
      colors: [Color(0xFFF8E8EE), Color(0xFFFFB7C5), Color(0xFFE8D5A3)],
    ),
    WallpaperItem(
      id: 'ani_storm',
      name: 'Storm Peak',
      category: 'Anime',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_anime_storm.png',
      colors: [Color(0xFF1B1030), Color(0xFF4A3B6E), Color(0xFFB8A4FF)],
    ),

    // Nature — photo assets
    WallpaperItem(
      id: 'nat_mist_lake',
      name: 'Mist Lake',
      category: 'Nature',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_mist_lake.png',
      colors: [Color(0xFF0B1C24), Color(0xFF1E4A55), Color(0xFF7EE0D6)],
    ),
    WallpaperItem(
      id: 'nat_forest',
      name: 'Forest Path',
      category: 'Nature',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_forest_path.png',
      colors: [Color(0xFF0E1A12), Color(0xFF2F5A3A), Color(0xFFA8D5A2)],
    ),
    WallpaperItem(
      id: 'nat_ocean',
      name: 'Ocean Crest',
      category: 'Nature',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_ocean_wave.png',
      colors: [Color(0xFF061018), Color(0xFF0E3A52), Color(0xFF8EC5FF)],
    ),
    WallpaperItem(
      id: 'nat_dunes',
      name: 'Gold Dunes',
      category: 'Nature',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_dunes.png',
      colors: [Color(0xFF1A1208), Color(0xFFC47A3A), Color(0xFFE8D5A3)],
    ),

    // Aesthetic — soft / anime-inspired originals
    WallpaperItem(
      id: 'aes_pastel',
      name: 'Pastel Sky',
      category: 'Aesthetic',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_pastel_sky.png',
      colors: [Color(0xFFF7E8F0), Color(0xFFD4B8E8), Color(0xFF8EC5FF)],
    ),
    WallpaperItem(
      id: 'aes_sakura',
      name: 'Sakura Drift',
      category: 'Aesthetic',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_sakura.png',
      colors: [Color(0xFFF8E8EE), Color(0xFFFFB7C5), Color(0xFFE8D5A3)],
    ),
    WallpaperItem(
      id: 'aes_night',
      name: 'Neon Rain',
      category: 'Aesthetic',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_night_city.png',
      colors: [Color(0xFF0A0D14), Color(0xFF2A1B4A), Color(0xFF7EE0D6)],
    ),
    WallpaperItem(
      id: 'aes_soft_dusk',
      name: 'Soft Dusk',
      category: 'Aesthetic',
      style: WallpaperStyle.aesthetic,
      colors: [Color(0xFF1B1030), Color(0xFF7A3B6E), Color(0xFFE8D5A3)],
    ),

    // Texture — linen asset + procedural papers
    WallpaperItem(
      id: 'tex_linen',
      name: 'Warm Linen',
      category: 'Texture',
      style: WallpaperStyle.image,
      assetPath: 'assets/wallpapers/wp_linen.png',
      colors: [Color(0xFFF4F1EA), Color(0xFFE7E1D4), Color(0xFF2A2620)],
    ),
    WallpaperItem(
      id: 'tex_paper',
      name: 'Soft Paper',
      category: 'Texture',
      style: WallpaperStyle.texture,
      colors: [Color(0xFFF7F4EE), Color(0xFFE8E0D4), Color(0xFFC4B5A0)],
    ),
    WallpaperItem(
      id: 'tex_slate',
      name: 'Slate Grain',
      category: 'Texture',
      style: WallpaperStyle.texture,
      colors: [Color(0xFF1A1E24), Color(0xFF2A3038), Color(0xFF5EEAD4)],
    ),
    WallpaperItem(
      id: 'tex_coral',
      name: 'Coral Dust',
      category: 'Texture',
      style: WallpaperStyle.texture,
      colors: [Color(0xFF1A1012), Color(0xFF4A2830), Color(0xFFFF9BB3)],
    ),

    // Dark Glass
    WallpaperItem(
      id: 'dark_aurora',
      name: 'Aurora Ink',
      category: 'Dark Glass',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF070A12), Color(0xFF12333A), Color(0xFF7EE0D6)],
    ),
    WallpaperItem(
      id: 'dark_violet',
      name: 'Night Orchid',
      category: 'Dark Glass',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF0B0714), Color(0xFF2A1B4A), Color(0xFFB8A4FF)],
    ),
    WallpaperItem(
      id: 'dark_ember',
      name: 'Ember Glass',
      category: 'Dark Glass',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF14080A), Color(0xFF4A1822), Color(0xFFFF9BB3)],
    ),
    WallpaperItem(
      id: 'dark_tide',
      name: 'Deep Tide',
      category: 'Dark Glass',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF061018), Color(0xFF0E3A52), Color(0xFF8EC5FF)],
    ),

    // AMOLED
    WallpaperItem(
      id: 'amoled_void',
      name: 'True Void',
      category: 'AMOLED',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF000000), Color(0xFF0A0A0A), Color(0xFF1A1A1A)],
    ),
    WallpaperItem(
      id: 'amoled_cyan',
      name: 'Single Spark',
      category: 'AMOLED',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF000000), Color(0xFF04201C), Color(0xFF7EE0D6)],
    ),
    WallpaperItem(
      id: 'amoled_rose',
      name: 'Quiet Ember',
      category: 'AMOLED',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF000000), Color(0xFF1A0508), Color(0xFFFF9BB3)],
    ),
    WallpaperItem(
      id: 'amoled_ring',
      name: 'Thin Ring',
      category: 'AMOLED',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF000000), Color(0xFF0B1020), Color(0xFF8EC5FF)],
    ),

    // Minimal
    WallpaperItem(
      id: 'min_line',
      name: 'One Line',
      category: 'Minimal',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF0E1116), Color(0xFF1C222C), Color(0xFF7EE0D6)],
    ),
    WallpaperItem(
      id: 'min_dot',
      name: 'Single Dot',
      category: 'Minimal',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFF141414), Color(0xFF1A1A1A), Color(0xFFB8A4FF)],
    ),
    WallpaperItem(
      id: 'min_split',
      name: 'Quiet Split',
      category: 'Minimal',
      style: WallpaperStyle.gradient,
      colors: [Color(0xFFF4F1EA), Color(0xFFE7E1D4), Color(0xFF2A2620)],
    ),
    WallpaperItem(
      id: 'min_horizon',
      name: 'Soft Horizon',
      category: 'Minimal',
      style: WallpaperStyle.aesthetic,
      colors: [Color(0xFF0B1C28), Color(0xFF4A7D9A), Color(0xFFE8F4FF)],
    ),
  ];

  static List<WallpaperItem> get assetItems =>
      items.where((e) => e.hasAsset).toList();

  static List<String> get assetCategories => [
        for (final category in categories)
          if (byCategory(category).any((e) => e.hasAsset)) category,
      ];

  static WallpaperItem? byId(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  static List<WallpaperItem> byCategory(String category) =>
      items.where((e) => e.category == category).toList();
}
