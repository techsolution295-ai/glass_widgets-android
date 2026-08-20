import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../models/widget_customization.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _favoritesKey = 'favorites';
  static const _themeKey = 'theme_mode';
  static const _notifyKey = 'notifications_enabled';
  static const _defaultStyleKey = 'default_glass_style';
  static const _configPrefix = 'widget_config_';
  static const _pendingPrefix = 'pending_widget_';

  Set<String> favorites() {
    return (_prefs.getStringList(_favoritesKey) ?? const []).toSet();
  }

  Future<void> toggleFavorite(String id) async {
    final next = favorites();
    if (!next.add(id)) next.remove(id);
    await _prefs.setStringList(_favoritesKey, next.toList());
  }

  ThemeMode themeMode() {
    return switch (_prefs.getString(_themeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) {
    return _prefs.setString(_themeKey, mode.name);
  }

  bool notificationsEnabled() => _prefs.getBool(_notifyKey) ?? false;

  Future<void> setNotificationsEnabled(bool value) =>
      _prefs.setBool(_notifyKey, value);

  GlassStyle defaultStyle() {
    final id = _prefs.getString(_defaultStyleKey);
    return GlassStyle.values.firstWhere(
      (s) => s.name == id,
      orElse: () => GlassStyle.frosted,
    );
  }

  Future<void> setDefaultStyle(GlassStyle style) =>
      _prefs.setString(_defaultStyleKey, style.name);

  bool hasConfig(String widgetId) => _prefs.containsKey('$_configPrefix$widgetId');

  GlassConfig configFor(String widgetId) {
    final raw = _prefs.getString('$_configPrefix$widgetId');
    if (raw == null) return GlassConfig.forStyle(defaultStyle());
    return GlassConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveConfig(String widgetId, GlassConfig config) {
    return _prefs.setString('$_configPrefix$widgetId', jsonEncode(config.toJson()));
  }

  Future<void> savePending(String widgetId, Map<String, dynamic> extras) {
    final config = configFor(widgetId).toJson();
    return _prefs.setString(
      '$_pendingPrefix$widgetId',
      jsonEncode({...config, ...extras, 'widgetId': widgetId}),
    );
  }

  String? photoPath(String widgetId) => _prefs.getString('photo_$widgetId');

  Future<void> setPhotoPath(String widgetId, String path) =>
      _prefs.setString('photo_$widgetId', path);

  List<String> slideshowPaths(String widgetId) =>
      _prefs.getStringList('slides_$widgetId') ?? const [];

  Future<void> setSlideshowPaths(String widgetId, List<String> paths) =>
      _prefs.setStringList('slides_$widgetId', paths);

  String? shortcutPackage(String widgetId) =>
      _prefs.getString('shortcut_pkg_$widgetId');

  Future<void> setShortcutPackage(String widgetId, String packageName) =>
      _prefs.setString('shortcut_pkg_$widgetId', packageName);

  /// MIUI may recreate the Activity after setWallpaper; restore Wallpapers + preview.
  static const _resumeWallpaperKey = 'resume_wallpaper_id';
  static const _resumeWallpaperAtKey = 'resume_wallpaper_at';

  Future<void> markWallpaperResume(String wallpaperId) async {
    await _prefs.setString(_resumeWallpaperKey, wallpaperId);
    await _prefs.setInt(_resumeWallpaperAtKey, DateTime.now().millisecondsSinceEpoch);
  }

  String? consumeWallpaperResume() {
    final id = _prefs.getString(_resumeWallpaperKey);
    final at = _prefs.getInt(_resumeWallpaperAtKey) ?? 0;
    _prefs.remove(_resumeWallpaperKey);
    _prefs.remove(_resumeWallpaperAtKey);
    if (id == null) return null;
    // Only restore if setWallpaper happened in the last minute (Activity restart).
    final age = DateTime.now().millisecondsSinceEpoch - at;
    if (age < 0 || age > 60 * 1000) return null;
    return id;
  }

  static const _iconPackIdKey = 'applied_icon_pack_id';
  static const _iconPackTitleKey = 'applied_icon_pack_title';

  String? appliedIconPackId() => _prefs.getString(_iconPackIdKey);

  String? appliedIconPackTitle() => _prefs.getString(_iconPackTitleKey);

  Future<void> setAppliedIconPack({required String id, required String title}) async {
    await _prefs.setString(_iconPackIdKey, id);
    await _prefs.setString(_iconPackTitleKey, title);
  }

  static const _savedWidgetsKey = 'saved_widget_customizations';

  List<WidgetCustomization> savedWidgets() {
    final raw = _prefs.getString(_savedWidgetsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => WidgetCustomization.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((e) => e.id.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveWidgets(List<WidgetCustomization> items) {
    return _prefs.setString(
      _savedWidgetsKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }
}
