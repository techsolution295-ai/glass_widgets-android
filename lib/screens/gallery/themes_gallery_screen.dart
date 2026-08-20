import 'package:flutter/material.dart';

import '../../data/wallpapers.dart';
import '../../models/content_models.dart';
import '../../models/models.dart';
import '../../state/app_controller.dart';
import '../../ui/gallery/app_header.dart';
import '../../ui/gallery/category_chips.dart';
import '../../ui/gallery/content_states.dart';
import '../../ui/gallery/gallery_theme.dart';
import '../../ui/gallery/theme_phone_card.dart';
import '../../ui/motion.dart';
import '../content_detail_screen.dart';
import '../wallpapers_screen.dart';

class ThemesGalleryScreen extends StatefulWidget {
  const ThemesGalleryScreen({super.key});

  @override
  State<ThemesGalleryScreen> createState() => _ThemesGalleryScreenState();
}

class _ThemesGalleryScreenState extends State<ThemesGalleryScreen> {
  static const _all = 'All';
  static const _page = 48;
  String _category = _all;
  int _remoteLimit = _page;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppScope.of(context).refreshContent(force: true);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 720) {
      final total = _remoteTotal(AppScope.of(context));
      if (_remoteLimit >= total) return;
      setState(() => _remoteLimit += _page);
    }
  }

  List<WallpaperItem> _localPapers(String category) {
    final papers = WallpaperCatalog.assetItems;
    if (category == _all) return papers;
    return papers.where((e) => e.category == category).toList();
  }

  ContentItem _asContent(WallpaperItem paper) {
    final path = paper.assetPath ?? '';
    return ContentItem(
      id: paper.id,
      title: paper.name,
      category: paper.category,
      type: ContentType.wallpaper,
      thumbnail: path,
      image: path,
      source: 'Lustre',
      license: 'Bundled',
      previewMode: 'photo',
    );
  }

  List<ContentItem> _orderedItems(AppController app) {
    final local = _localPapers(_category).map(_asContent).toList();
    final remote = _remotePage(app);
    final seen = {for (final e in local) e.id};
    final remoteUnique = [for (final e in remote) if (seen.add(e.id)) e];

    if (_category != _all) return [...local, ...remoteUnique];

    final anime = [for (final e in local) if (e.category == 'Anime') e];
    final rest = [
      for (final e in local)
        if (e.category != 'Anime') e,
      ...remoteUnique,
    ];
    const beforeAnime = 4;
    if (rest.length <= beforeAnime) return [...rest, ...anime];
    return [
      ...rest.take(beforeAnime),
      ...anime,
      ...rest.skip(beforeAnime),
    ];
  }

  List<ContentCategory> _categories(AppController app) {
    final cats = [
      const ContentCategory(id: 'all', label: _all, icon: 'image'),
      ...app.catalog.categoriesFor(ContentType.theme).where((c) => c.label != _all),
      ...app.catalog.categoriesFor(ContentType.wallpaper).where((c) => c.label != _all),
      for (final label in ['Nature', 'Aesthetic', 'Texture', 'Anime'])
        if (WallpaperCatalog.assetCategories.contains(label))
          ContentCategory(id: label.toLowerCase(), label: label, icon: _chipIcon(label)),
    ];
    final seen = <String>{};
    return [
      for (final c in cats)
        if (seen.add(c.label.toLowerCase())) c,
    ];
  }

  static String _chipIcon(String label) => switch (label) {
        'Anime' => 'spark',
        'Nature' => 'leaf',
        'Aesthetic' => 'palette',
        'Texture' => 'image',
        _ => 'image',
      };

  List<ContentItem> _remotePage(AppController app) {
    final remote = [
      ...app.catalog.filter(type: ContentType.theme, category: _category),
      ...app.catalog.filter(type: ContentType.wallpaper, category: _category),
    ];
    final limit = _remoteLimit;
    if (limit >= remote.length) return remote;
    return remote.take(limit).toList();
  }

  int _remoteTotal(AppController app) {
    return app.catalog.filter(type: ContentType.theme, category: _category).length +
        app.catalog.filter(type: ContentType.wallpaper, category: _category).length;
  }

  void _open(BuildContext context, ContentItem item) {
    final paper = WallpaperCatalog.byId(item.id);
    if (paper != null && paper.hasAsset) {
      Navigator.push(
        context,
        SoftPageRoute(builder: (_) => WallpaperPreviewScreen(item: paper)),
      );
      return;
    }
    Navigator.push(
      context,
      SoftPageRoute(builder: (_) => ContentDetailScreen(item: item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final items = _orderedItems(app);
    final moreRemote = _remotePage(app).length < _remoteTotal(app);

    return Column(
      children: [
        const HomeGreetingHeader(),
        CategoryChips(
          categories: _categories(app),
          selected: _category,
          onSelect: (v) => setState(() => _category = v),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: RefreshIndicator(
            color: GalleryColors.accent,
            onRefresh: () async {
              _remoteLimit = _page;
              await app.refreshContent(force: true);
            },
            child: items.isEmpty
                ? ListView(
                    physics: GalleryScroll.physics,
                    children: const [
                      SizedBox(height: 160),
                      EmptyGalleryView(message: 'No templates in this set yet.'),
                    ],
                  )
                : CustomScrollView(
                    controller: _scroll,
                    physics: GalleryScroll.physics,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.54,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final item = items[index];
                              return ThemePhoneCard(
                                item: item,
                                onTap: () => _open(context, item),
                              );
                            },
                            childCount: items.length,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: SizedBox(height: moreRemote ? 8 : GalleryScroll.bottom)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
