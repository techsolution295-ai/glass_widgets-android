import 'package:flutter/material.dart';

import '../data/widget_templates.dart';
import '../state/app_controller.dart';
import '../ui/gallery/gallery_theme.dart';
import '../ui/gallery/gallery_tile.dart';
import '../ui/gallery/network_thumb.dart';
import '../ui/motion.dart';
import 'content_detail_screen.dart';
import 'widget_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final online = app.catalog.search(_query);
    final templates = WidgetTemplates.search(_query);
    final empty = _query.trim().isEmpty;

    return Scaffold(
      backgroundColor: GalleryColors.bg,
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: GalleryColors.bg,
        foregroundColor: GalleryColors.text,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'pink, clock, cute, neon…',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: empty
                  ? const Center(
                      child: Text(
                        'Search themes, wallpapers, icons, and widgets.',
                        style: TextStyle(color: GalleryColors.muted),
                      ),
                    )
                  : ListView(
                      children: [
                        if (online.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Text('Library', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                          ...online.map(
                            (item) => GalleryTile(
                              leading: SizedBox(
                                width: 48,
                                height: 48,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: item.gridImage.isEmpty
                                      ? const ColoredBox(color: GalleryColors.accentSoft)
                                      : NetworkThumb(url: item.gridImage, memCacheWidth: 96),
                                ),
                              ),
                              title: item.title,
                              subtitle: '${item.type.name} · ${item.category}',
                              onTap: () => Navigator.push(
                                context,
                                SoftPageRoute(builder: (_) => ContentDetailScreen(item: item)),
                              ),
                            ),
                          ),
                        ],
                        if (templates.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.fromLTRB(0, 16, 0, 8),
                            child: Text('Widgets', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                          ...templates.map(
                            (item) => GalleryTile(
                              title: item.name,
                              subtitle: '${item.category} · ${item.size.label}',
                              onTap: () => Navigator.push(
                                context,
                                SoftPageRoute(builder: (_) => WidgetDetailsScreen(template: item)),
                              ),
                            ),
                          ),
                        ],
                        if (online.isEmpty && templates.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 48),
                            child: Center(child: Text('No matches.', style: TextStyle(color: GalleryColors.muted))),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
