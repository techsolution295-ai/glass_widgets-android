import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../config/content_config.dart';
import '../models/content_models.dart';

class ContentApiException implements Exception {
  ContentApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ContentApi {
  ContentApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ContentCatalog> fetchRemote() async {
    Object? lastError;
    for (final url in ContentConfig.remoteCatalogUrls) {
      try {
        final response = await _client
            .get(Uri.parse(url), headers: const {'Accept': 'application/json'})
            .timeout(ContentConfig.connectTimeout);
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return _decode(response.body);
        }
        lastError = ContentApiException('Catalog HTTP ${response.statusCode}');
      } catch (e) {
        lastError = e;
      }
    }
    throw ContentApiException(lastError?.toString() ?? 'Could not load online catalog');
  }

  Future<ContentCatalog> fetchBundled() async {
    final raw = await rootBundle.loadString(ContentConfig.catalogAsset);
    return _decode(raw);
  }

  ContentCatalog _decode(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw ContentApiException('Catalog JSON is not an object');
    }
    final catalog = ContentCatalog.fromJson(Map<String, dynamic>.from(decoded));
    if (catalog.items.isEmpty) {
      throw ContentApiException('Catalog JSON has no items');
    }
    return catalog;
  }
}
