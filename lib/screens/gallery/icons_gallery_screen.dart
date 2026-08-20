import 'package:flutter/material.dart';

import '../../models/content_models.dart';
import '../../state/app_controller.dart';
import '../../ui/gallery/app_header.dart';
import '../../ui/gallery/category_chips.dart';
import '../../ui/gallery/content_states.dart';
import '../../ui/gallery/gallery_theme.dart';
import '../../ui/gallery/icon_pack_card.dart';
import '../../ui/motion.dart';
import '../content_detail_screen.dart';

class IconsGalleryScreen extends StatefulWidget {
  const IconsGalleryScreen({super.key});

  @override
  State<IconsGalleryScreen> createState() => _IconsGalleryScreenState();
}

class _IconsGalleryScreenState extends State<IconsGalleryScreen> {
  String _category = 'All';
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 320) {
        AppScope.of(context).loadMore(ContentType.icon);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cats = app.catalog.categoriesFor(ContentType.icon);
    final items = app.repository.page(type: ContentType.icon, category: _category, limit: app.iconLimit);

    return Column(
      children: [
        const IconsGreetingHeader(),
        CategoryChips(categories: cats, selected: _category, onSelect: (v) => setState(() => _category = v)),
        const SizedBox(height: 12),
        Expanded(
          child: RefreshIndicator(
            color: GalleryColors.accent,
            onRefresh: () => app.refreshContent(force: true),
            child: items.isEmpty
                ? ListView(children: const [SizedBox(height: 160), EmptyGalleryView()])
                : ListView.builder(
                    controller: _scroll,
                    physics: GalleryScroll.physics,
                    padding: const EdgeInsets.only(bottom: GalleryScroll.bottom),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return FadeRise(
                        delay: Duration(milliseconds: 40 * index.clamp(0, 8)),
                        child: IconPackCard(
                          item: item,
                          onTap: () => Navigator.push(
                            context,
                            SoftPageRoute(builder: (_) => ContentDetailScreen(item: item)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
