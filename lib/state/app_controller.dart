import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

class AppController extends ChangeNotifier {
  AppController(this.storage);

  final StorageService storage;

  late Set<String> _favorites = storage.favorites();
  late ThemeMode _themeMode = storage.themeMode();
  late bool _notifications = storage.notificationsEnabled();
  late GlassStyle _defaultStyle = storage.defaultStyle();
  final Map<String, GlassConfig> _configs = {};

  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notifications;
  GlassStyle get defaultStyle => _defaultStyle;
  Set<String> get favoriteIds => _favorites;

  List<WidgetItem> get favoriteWidgets =>
      WidgetCatalog.items.where((e) => _favorites.contains(e.id)).toList();

  bool isFavorite(String id) => _favorites.contains(id);

  GlassConfig configFor(WidgetItem item) {
    return _configs.putIfAbsent(item.id, () {
      if (storage.hasConfig(item.id)) return storage.configFor(item.id);
      return GlassConfig.forStyle(item.defaultStyle);
    });
  }

  Future<void> toggleFavorite(String id) async {
    await storage.toggleFavorite(id);
    _favorites = storage.favorites();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await storage.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    _notifications = value;
    await storage.setNotificationsEnabled(value);
    notifyListeners();
  }

  Future<void> setDefaultStyle(GlassStyle style) async {
    _defaultStyle = style;
    await storage.setDefaultStyle(style);
    notifyListeners();
  }

  Future<void> saveConfig(String widgetId, GlassConfig config) async {
    _configs[widgetId] = config;
    await storage.saveConfig(widgetId, config);
    notifyListeners();
  }

  static Future<AppController> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppController(StorageService(prefs));
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}
