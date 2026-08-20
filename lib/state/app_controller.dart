import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/catalog.dart';
import '../models/content_models.dart';
import '../models/models.dart';
import '../models/widget_customization.dart';
import '../services/content_api.dart';
import '../services/content_cache.dart';
import '../services/content_repository.dart';
import '../services/download_service.dart';
import '../services/native_bridge.dart';
import '../services/storage_service.dart';

class AppController extends ChangeNotifier {
  AppController(this.storage, this.contentCache, this.repository, this.downloads);

  final StorageService storage;
  final ContentCache contentCache;
  final ContentRepository repository;
  final DownloadService downloads;

  late Set<String> _favorites = storage.favorites();
  late ThemeMode _themeMode = storage.themeMode();
  late bool _notifications = storage.notificationsEnabled();
  late GlassStyle _defaultStyle = storage.defaultStyle();
  late List<WidgetCustomization> _savedWidgets = storage.savedWidgets();
  final Map<String, GlassConfig> _configs = {};

  int _themeLimit = 20;
  int _widgetLimit = 20;
  int _iconLimit = 20;
  int _wallpaperLimit = 20;
  List<InstalledApp> _installedApps = const [];
  Future<void>? _appsFuture;
  int _appsIconLimit = 0;

  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notifications;
  GlassStyle get defaultStyle => _defaultStyle;
  Set<String> get favoriteIds => _favorites;
  int get coins => contentCache.coins();
  ContentCatalog get catalog => repository.catalog;
  ContentLoadState get contentState => repository.state;
  String? get contentError => repository.errorMessage;
  bool get contentFromCache => repository.fromCache;

  int get themeLimit => _themeLimit;
  int get widgetLimit => _widgetLimit;
  int get iconLimit => _iconLimit;
  int get wallpaperLimit => _wallpaperLimit;
  List<InstalledApp> get installedApps => _installedApps;
  String? get appliedIconPackId => storage.appliedIconPackId();
  String? get appliedIconPackTitle => storage.appliedIconPackTitle();
  List<WidgetCustomization> get savedWidgets => List.unmodifiable(_savedWidgets);

  List<WidgetItem> get favoriteWidgets =>
      WidgetCatalog.items.where((e) => _favorites.contains(e.id)).toList();

  List<ContentItem> get favoriteContent =>
      catalog.items.where((e) => _favorites.contains(e.id)).toList();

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

  Future<void> upsertSavedWidget(WidgetCustomization item) async {
    final next = [..._savedWidgets];
    final index = next.indexWhere((e) => e.id == item.id);
    final stored = item.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch);
    if (index >= 0) {
      next[index] = stored;
    } else {
      next.insert(0, stored);
    }
    _savedWidgets = next;
    await storage.saveWidgets(_savedWidgets);
    notifyListeners();
  }

  Future<void> deleteSavedWidget(String id) async {
    _savedWidgets = _savedWidgets.where((e) => e.id != id).toList();
    await storage.saveWidgets(_savedWidgets);
    notifyListeners();
  }

  Future<void> refreshContent({bool force = false}) async {
    await repository.refresh(force: force);
    _themeLimit = 20;
    _widgetLimit = 20;
    _iconLimit = 20;
    _wallpaperLimit = 20;
    notifyListeners();
  }

  void loadMore(ContentType type) {
    final total = catalog.filter(type: type).length;
    if (limitFor(type) >= total) return;
    switch (type) {
      case ContentType.theme:
        _themeLimit += 20;
      case ContentType.widget:
        _widgetLimit += 20;
      case ContentType.icon:
        _iconLimit += 20;
      case ContentType.wallpaper:
        _wallpaperLimit += 20;
    }
    notifyListeners();
  }

  int limitFor(ContentType type) => switch (type) {
        ContentType.theme => _themeLimit,
        ContentType.widget => _widgetLimit,
        ContentType.icon => _iconLimit,
        ContentType.wallpaper => _wallpaperLimit,
      };

  Future<int> claimDailyBonus() async {
    final next = await contentCache.claimDailyBonus();
    notifyListeners();
    return next;
  }

  Future<void> ensureInstalledApps({int iconLimit = 16}) {
    if (_appsFuture != null && _appsIconLimit >= iconLimit && _installedApps.isNotEmpty) {
      return _appsFuture!;
    }
    _appsIconLimit = iconLimit;
    _appsFuture = _loadInstalledApps(iconLimit);
    return _appsFuture!;
  }

  Future<void> _loadInstalledApps(int iconLimit) async {
    _installedApps = await NativeBridge.installedApps(iconLimit: iconLimit);
    notifyListeners();
  }

  Future<void> setAppliedIconPack({required String id, required String title}) async {
    await storage.setAppliedIconPack(id: id, title: title);
    notifyListeners();
  }

  static Future<AppController> load() async {
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    final cache = ContentCache(prefs);
    final repo = ContentRepository(api: ContentApi(client: http.Client()), cache: cache);
    await repo.hydrate();
    final app = AppController(storage, cache, repo, DownloadService(repo));
    unawaited(app.refreshContent());
    unawaited(Future<void>.delayed(const Duration(milliseconds: 800), app.ensureInstalledApps));
    return app;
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

  static AppController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppScope>()?.notifier;
  }
}

