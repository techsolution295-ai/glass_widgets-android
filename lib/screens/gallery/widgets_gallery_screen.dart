import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/widget_templates.dart';
import '../../state/app_controller.dart';
import '../../ui/gallery/app_header.dart';
import '../../ui/gallery/gallery_theme.dart';
import '../../ui/motion.dart';
import '../../ui/widget_templates/template_preview.dart';
import '../widget_details_screen.dart';

class WidgetsGalleryScreen extends StatefulWidget {
  const WidgetsGalleryScreen({super.key, this.showHeader = true, this.initialCategory});

  final bool showHeader;
  final String? initialCategory;

  @override
  State<WidgetsGalleryScreen> createState() => _WidgetsGalleryScreenState();
}

class _WidgetsGalleryScreenState extends State<WidgetsGalleryScreen> {
  String _category = 'All';
  String _query = '';
  bool _searching = false;
  final _search = TextEditingController();

  static const _chips = WidgetTemplates.categories;

  @override
  void initState() {
    super.initState();
    final start = widget.initialCategory;
    if (start != null && _chips.contains(start)) _category = start;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<WidgetTemplate> _items(Set<String> favorites) {
    var items = WidgetTemplates.all;
    if (_category == 'Favorites') {
      items = items.where((e) => favorites.contains(e.id)).toList();
    } else if (_category != 'All') {
      items = items.where((e) => e.category == _category).toList();
    }
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items
        .where(
          (e) =>
              e.name.toLowerCase().contains(q) ||
              e.category.toLowerCase().contains(q) ||
              e.widgetId.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 720 ? 3 : 2;
    final items = _items(app.favoriteIds);
    final showFeatured = _category == 'All' && _query.isEmpty;
    final featured = showFeatured ? items.where((e) => e.featured).take(6).toList() : const <WidgetTemplate>[];
    final featuredIds = {for (final e in featured) e.id};
    final rest = featured.isEmpty ? items : items.where((e) => !featuredIds.contains(e.id)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHeader)
          GalleryPageHeader(
            eyebrow: GalleryPageHeader.weekday(),
            title: 'Glass widgets',
            trailing: IconButton(
              tooltip: 'Search',
              onPressed: () => setState(() {
                _searching = !_searching;
                if (!_searching) {
                  _search.clear();
                  _query = '';
                }
              }),
              icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded, color: GalleryColors.text),
            ),
          ),
        if (_searching)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Clock, battery, photo…',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            itemCount: _chips.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final label = _chips[index];
              final on = label == _category;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _category = label);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? GalleryColors.accent : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: on ? GalleryColors.accent : const Color(0xFFE4E4EA)),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: on ? Colors.white : GalleryColors.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'No templates here yet. Favorite a widget to see it in this list.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: GalleryColors.muted, height: 1.4),
                    ),
                  ),
                )
              : CustomScrollView(
                  physics: GalleryScroll.physics,
                  slivers: [
                    if (featured.isNotEmpty) ...[
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(18, 2, 18, 10),
                          child: Text(
                            'Featured',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                          ),
                        ),
                      ),
                      _grid(featured, columns),
                    ],
                    if (rest.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(18, featured.isEmpty ? 2 : 16, 18, 10),
                          child: Text(
                            _category == 'All' ? 'All templates' : _category,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                          ),
                        ),
                      ),
                      _grid(rest, columns),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: GalleryScroll.bottom)),
                  ],
                ),
        ),
      ],
    );
  }

  SliverPadding _grid(List<WidgetTemplate> items, int columns) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.84,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = items[index];
            return _TemplateCard(
              template: item,
              onTap: () => Navigator.push(
                context,
                SoftPageRoute(builder: (_) => WidgetDetailsScreen(template: item)),
              ),
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.onTap});

  final WidgetTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0,
      shadowColor: const Color(0x14000000),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4))],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: TemplatePreview(template: template)),
                const SizedBox(height: 8),
                Text(
                  template.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: GalleryColors.text),
                ),
                Text(
                  '${template.category} · ${template.size.label}',
                  style: const TextStyle(color: GalleryColors.muted, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
