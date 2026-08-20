/// Public content endpoints. No private secrets belong here.
///
/// Remote JSON is hosted from this GitHub repo and served by jsDelivr (free CDN).
/// After you push updates to `/content`, the app picks them up without a rebuild.
class ContentConfig {
  ContentConfig._();

  static const catalogAsset = 'content/catalog.json';

  /// jsDelivr first (CDN cache), GitHub raw as fallback.
  static const remoteCatalogUrls = <String>[
    'https://cdn.jsdelivr.net/gh/techsolution295-ai/glass_widgets-android@main/content/catalog.json',
    'https://raw.githubusercontent.com/techsolution295-ai/glass_widgets-android/main/content/catalog.json',
  ];

  static const connectTimeout = Duration(seconds: 10);
  static const pageSize = 20;
  static const cacheTtl = Duration(hours: 12);
}
