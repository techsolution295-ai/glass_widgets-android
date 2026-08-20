enum ContentType { theme, wallpaper, icon, widget }

enum ContentLoadState { idle, loading, ready, offline, error }

class ContentCategory {
  const ContentCategory({
    required this.id,
    required this.label,
    this.icon,
    this.types = const [],
  });

  final String id;
  final String label;
  final String? icon;
  final List<ContentType> types;

  factory ContentCategory.fromJson(Map<String, dynamic> json) {
    final typeRaw = json['types'];
    return ContentCategory(
      id: json['id'] as String? ?? json['label'] as String? ?? 'all',
      label: json['label'] as String? ?? 'All',
      icon: json['icon'] as String?,
      types: typeRaw is List
          ? typeRaw.map((e) => contentTypeFrom(e.toString())).whereType<ContentType>().toList()
          : const [],
    );
  }
}

class ContentItem {
  const ContentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.thumbnail,
    required this.image,
    this.preview,
    this.wideThumbnail,
    this.downloadUrl,
    this.tags = const [],
    this.isPremium = false,
    this.featured = false,
    this.popular = false,
    this.isNew = false,
    this.live = false,
    this.author = 'Lustre',
    this.source = 'Unsplash',
    this.license = 'Unsplash License',
    this.widgetId,
    this.icons = const [],
    this.previewMode = 'photo',
    this.swatches = const [],
    this.glyphs = const [],
  });

  final String id;
  final String title;
  final String category;
  final ContentType type;
  final String thumbnail;
  final String image;
  final String? preview;
  final String? wideThumbnail;
  final String? downloadUrl;
  final List<String> tags;
  final bool isPremium;
  final bool featured;
  final bool popular;
  final bool isNew;
  final bool live;
  final String author;
  final String source;
  final String license;
  final String? widgetId;
  final List<String> icons;
  final String previewMode;
  final List<String> swatches;
  final List<String> glyphs;

  String get fullImage => downloadUrl ?? image;
  String get gridImage => thumbnail.isNotEmpty ? thumbnail : image;

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (title.toLowerCase().contains(q)) return true;
    if (category.toLowerCase().contains(q)) return true;
    if (type.name.toLowerCase().contains(q)) return true;
    return tags.any((t) => t.toLowerCase().contains(q));
  }

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    List<String> strings(dynamic value) {
      if (value is List) return value.map((e) => e.toString()).toList();
      if (value is String && value.isNotEmpty) {
        return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }
      return const [];
    }

    return ContentItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? json['name'] as String? ?? 'Untitled',
      category: json['category'] as String? ?? 'All',
      type: contentTypeFrom(json['type']?.toString()) ?? ContentType.wallpaper,
      thumbnail: json['thumbnail'] as String? ?? json['thumb'] as String? ?? '',
      image: json['image'] as String? ?? json['url'] as String? ?? '',
      preview: json['preview'] as String?,
      wideThumbnail: json['wideThumbnail'] as String? ?? json['wide'] as String?,
      downloadUrl: json['downloadUrl'] as String? ?? json['download'] as String?,
      tags: strings(json['tags']),
      isPremium: json['isPremium'] as bool? ?? false,
      featured: json['featured'] as bool? ?? false,
      popular: json['popular'] as bool? ?? false,
      isNew: json['isNew'] as bool? ?? json['new'] as bool? ?? false,
      live: json['live'] as bool? ?? false,
      author: json['author'] as String? ?? json['photographer'] as String? ?? 'Lustre',
      source: json['source'] as String? ?? '',
      license: json['license'] as String? ?? '',
      widgetId: json['widgetId'] as String?,
      icons: strings(json['icons']),
      previewMode: json['previewMode'] as String? ?? 'photo',
      swatches: strings(json['swatches']),
      glyphs: strings(json['glyphs']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'type': type.name,
        'thumbnail': thumbnail,
        'image': image,
        'preview': preview,
        'wideThumbnail': wideThumbnail,
        'downloadUrl': downloadUrl,
        'tags': tags,
        'isPremium': isPremium,
        'featured': featured,
        'popular': popular,
        'isNew': isNew,
        'live': live,
        'author': author,
        'source': source,
        'license': license,
        'widgetId': widgetId,
        'icons': icons,
        'previewMode': previewMode,
        'swatches': swatches,
        'glyphs': glyphs,
      };
}

class ContentCatalog {
  const ContentCatalog({
    this.version = 1,
    this.categories = const [],
    this.items = const [],
  });

  final int version;
  final List<ContentCategory> categories;
  final List<ContentItem> items;

  List<ContentItem> ofType(ContentType type) => items.where((e) => e.type == type).toList();

  List<ContentCategory> categoriesFor(ContentType type) {
    final typed = categories.where((c) => c.types.isEmpty || c.types.contains(type)).toList();
    if (typed.isNotEmpty) return typed;
    final labels = <String>{'All'};
    for (final item in ofType(type)) {
      labels.add(item.category);
    }
    return labels.map((l) => ContentCategory(id: l.toLowerCase(), label: l, types: [type])).toList();
  }

  List<ContentItem> filter({
    required ContentType type,
    String category = 'All',
    String query = '',
  }) {
    var list = ofType(type);
    if (category.isNotEmpty && category != 'All') {
      list = list.where((e) => e.category.toLowerCase() == category.toLowerCase()).toList();
    }
    if (query.trim().isNotEmpty) {
      list = list.where((e) => e.matchesQuery(query)).toList();
    }
    return list;
  }

  List<ContentItem> search(String query) {
    final q = query.trim();
    if (q.isEmpty) return const [];
    return items.where((e) => e.matchesQuery(q)).toList();
  }

  ContentItem? byId(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  factory ContentCatalog.fromJson(Map<String, dynamic> json) {
    final cats = json['categories'];
    final rawItems = json['items'] ?? json['data'];
    return ContentCatalog(
      version: (json['version'] as num?)?.toInt() ?? 1,
      categories: cats is List
          ? cats.whereType<Map>().map((e) => ContentCategory.fromJson(Map<String, dynamic>.from(e))).toList()
          : const [],
      items: rawItems is List
          ? rawItems.whereType<Map>().map((e) => ContentItem.fromJson(Map<String, dynamic>.from(e))).toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'version': version,
        'categories': [
          for (final c in categories)
            {'id': c.id, 'label': c.label, 'icon': c.icon, 'types': c.types.map((e) => e.name).toList()},
        ],
        'items': [for (final i in items) i.toJson()],
      };
}

ContentType? contentTypeFrom(String? raw) {
  return switch (raw?.toLowerCase()) {
    'theme' || 'themes' => ContentType.theme,
    'wallpaper' || 'wallpapers' || 'paper' => ContentType.wallpaper,
    'icon' || 'icons' || 'iconpack' || 'icon_pack' => ContentType.icon,
    'widget' || 'widgets' => ContentType.widget,
    _ => null,
  };
}
