import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../config/content_config.dart';
import '../data/online_catalog.dart';
import '../models/content_models.dart';
import 'content_api.dart';
import 'content_cache.dart';

class ContentRepository {
  ContentRepository({
    required ContentApi api,
    required ContentCache cache,
    CacheManager? images,
    http.Client? client,
  })  : _api = api, // ignore: prefer_initializing_formals
        _cache = cache, // ignore: prefer_initializing_formals
        _images = images ?? DefaultCacheManager(),
        _client = client ?? http.Client();

  final ContentApi _api;
  final ContentCache _cache;
  final CacheManager _images;
  final http.Client _client;

  ContentCatalog catalog = OnlineCatalogSeed.build();
  ContentLoadState state = ContentLoadState.idle;
  String? errorMessage;
  bool fromCache = false;

  Future<void> hydrate() async {
    final cached = _cache.catalog();
    if (cached != null && cached.items.isNotEmpty) {
      catalog = cached;
      fromCache = true;
      state = ContentLoadState.ready;
    } else {
      catalog = OnlineCatalogSeed.build();
      state = ContentLoadState.ready;
    }
  }

  Future<void> refresh({bool force = false}) async {
    if (!force && _cache.cachedAt() != null) {
      final age = DateTime.now().millisecondsSinceEpoch - _cache.cachedAt()!;
      if (age >= 0 && age < ContentConfig.cacheTtl.inMilliseconds && catalog.items.isNotEmpty) {
        state = ContentLoadState.ready;
        return;
      }
    }

    state = ContentLoadState.loading;
    errorMessage = null;
    try {
      final remote = await _api.fetchRemote();
      catalog = remote;
      fromCache = false;
      await _cache.saveCatalog(jsonEncode(remote.toJson()));
      state = ContentLoadState.ready;
    } catch (e) {
      try {
        final bundled = await _api.fetchBundled();
        catalog = bundled;
        fromCache = false;
        await _cache.saveCatalog(jsonEncode(bundled.toJson()));
        state = ContentLoadState.ready;
      } catch (_) {
        final cached = _cache.catalog();
        if (cached != null && cached.items.isNotEmpty) {
          catalog = cached;
          fromCache = true;
          state = ContentLoadState.offline;
          errorMessage = 'Showing saved library. Connect to refresh.';
        } else {
          catalog = OnlineCatalogSeed.build();
          fromCache = false;
          state = ContentLoadState.offline;
          errorMessage = 'Offline — using the built-in library.';
        }
      }
    }
  }

  List<ContentItem> page({
    required ContentType type,
    String category = 'All',
    String query = '',
    required int limit,
  }) {
    final all = catalog.filter(type: type, category: category, query: query);
    if (limit >= all.length) return all;
    return all.take(limit).toList();
  }

  Future<Uint8List> downloadBytes(String url) async {
    final file = await _images.getSingleFile(url);
    return file.readAsBytes();
  }

  Future<Uint8List> downloadWithProgress(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      final file = await _images.getSingleFile(url);
      onProgress?.call(1);
      return file.readAsBytes();
    } catch (_) {
      final response = await _client.get(Uri.parse(url)).timeout(ContentConfig.connectTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ContentApiException('Download failed (${response.statusCode})');
      }
      onProgress?.call(1);
      return response.bodyBytes;
    }
  }

  Future<String> cacheFilePath(String url) async {
    final file = await _images.getSingleFile(url);
    return file.path;
  }

  Future<String> documentsDir() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }
}
