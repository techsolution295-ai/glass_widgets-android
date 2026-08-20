import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/content_models.dart';

class ContentCache {
  ContentCache(this._prefs);

  final SharedPreferences _prefs;

  static const _jsonKey = 'content_catalog_json';
  static const _atKey = 'content_catalog_at';
  static const _coinsKey = 'gallery_coins';
  static const _lastBonusKey = 'gallery_daily_bonus_day';

  String? catalogJson() => _prefs.getString(_jsonKey);

  int? cachedAt() => _prefs.getInt(_atKey);

  Future<void> saveCatalog(String json) async {
    await _prefs.setString(_jsonKey, json);
    await _prefs.setInt(_atKey, DateTime.now().millisecondsSinceEpoch);
  }

  ContentCatalog? catalog() {
    final raw = catalogJson();
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return ContentCatalog.fromJson(decoded);
      if (decoded is Map) return ContentCatalog.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {}
    return null;
  }

  int coins() => _prefs.getInt(_coinsKey) ?? 50;

  Future<void> setCoins(int value) => _prefs.setInt(_coinsKey, value);

  bool claimedBonusToday() {
    final today = DateTime.now();
    final stamp = '${today.year}-${today.month}-${today.day}';
    return _prefs.getString(_lastBonusKey) == stamp;
  }

  Future<int> claimDailyBonus({int amount = 10}) async {
    if (claimedBonusToday()) return coins();
    final today = DateTime.now();
    await _prefs.setString(_lastBonusKey, '${today.year}-${today.month}-${today.day}');
    final next = coins() + amount;
    await setCoins(next);
    return next;
  }
}
