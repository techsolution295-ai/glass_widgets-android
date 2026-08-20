import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/catalog.dart';
import '../../data/widget_templates.dart';
import '../../models/content_models.dart';
import '../../models/widget_customization.dart';
import '../../screens/apply_icons_screen.dart';
import '../../screens/content_detail_screen.dart';
import '../../screens/widget_details_screen.dart';
import '../../screens/widget_studio_screen.dart';
import '../../state/app_controller.dart';
import '../../ui/gallery/app_header.dart';
import '../../ui/gallery/gallery_theme.dart';
import '../../ui/gallery/icon_pack_card.dart';
import '../../ui/gallery/theme_phone_card.dart';
import '../../ui/motion.dart';
import '../../ui/widget_templates/template_preview.dart';

class MyGalleryScreen extends StatelessWidget {
  const MyGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final saved = app.savedWidgets;
    final liked = app.favoriteContent;
    final likedTemplates = WidgetTemplates.all.where((e) => app.isFavorite(e.id)).toList();
    final papers = liked.where((e) => e.type == ContentType.theme || e.type == ContentType.wallpaper).toList();
    final packs = liked.where((e) => e.type == ContentType.icon).toList();
    final emptyLibrary = saved.isEmpty && liked.isEmpty && likedTemplates.isEmpty && app.appliedIconPackTitle == null;

    return Column(
      children: [
        GalleryPageHeader(
          eyebrow: GalleryPageHeader.weekday(),
          title: 'Your space',
        ),
        Expanded(
          child: ListView(
            physics: GalleryScroll.physics,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, GalleryScroll.bottom),
            children: [
              _StatsRow(
                widgets: saved.length,
                liked: liked.length + likedTemplates.length,
                iconTitle: app.appliedIconPackTitle,
              ),
              const SizedBox(height: 16),
              if (app.appliedIconPackTitle != null) ...[
                _ActiveStyleCard(
                  title: app.appliedIconPackTitle!,
                  onChange: () {
                    final id = app.appliedIconPackId;
                    final pack = id == null ? null : app.catalog.byId(id);
                    if (pack == null) return;
                    Navigator.push(
                      context,
                      SoftPageRoute(builder: (_) => ApplyIconsScreen(pack: pack)),
                    );
                  },
                ),
                const SizedBox(height: 22),
              ],
              if (emptyLibrary)
                _EmptyLibrary(onCreate: () => _openStudio(context))
              else ...[
                _SectionTitle(title: 'My widgets', count: saved.length),
                const SizedBox(height: 10),
                if (saved.isEmpty)
                  _EmptyCard(
                    icon: Icons.widgets_outlined,
                    title: 'Nothing saved yet',
                    body: 'Customize a glass widget, then tap Save. It stays on this phone.',
                    action: 'Create widget',
                    onAction: () => _openStudio(context),
                  )
                else
                  ...[
                    for (var i = 0; i < saved.length; i++)
                      FadeRise(
                        delay: Duration(milliseconds: 40 * i.clamp(0, 8)),
                        child: _SavedWidgetCard(
                          saved: saved[i],
                          onEdit: () => _editSaved(context, saved[i]),
                          onDelete: () => _deleteSaved(context, saved[i]),
                        ),
                      ),
                  ],
                const SizedBox(height: 26),
                _SectionTitle(
                  title: 'Liked',
                  count: papers.length + packs.length + likedTemplates.length,
                ),
                const SizedBox(height: 10),
                if (papers.isEmpty && packs.isEmpty && likedTemplates.isEmpty)
                  const _EmptyCard(
                    icon: Icons.favorite_border_rounded,
                    title: 'No favorites yet',
                    body: 'Tap the heart on a theme, wallpaper, icon pack, or widget to keep it here.',
                  )
                else ...[
                  if (papers.isNotEmpty)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: papers.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.54,
                      ),
                      itemBuilder: (context, index) {
                        final item = papers[index];
                        return ThemePhoneCard(
                          item: item,
                          onTap: () => Navigator.push(
                            context,
                            SoftPageRoute(builder: (_) => ContentDetailScreen(item: item)),
                          ),
                        );
                      },
                    ),
                  if (packs.isNotEmpty) ...[
                    if (papers.isNotEmpty) const SizedBox(height: 8),
                    ...packs.map(
                      (item) => _LikedPackRow(
                        item: item,
                        onTap: () => Navigator.push(
                          context,
                          SoftPageRoute(builder: (_) => ContentDetailScreen(item: item)),
                        ),
                      ),
                    ),
                  ],
                  if (likedTemplates.isNotEmpty) ...[
                    if (papers.isNotEmpty || packs.isNotEmpty) const SizedBox(height: 8),
                    ...likedTemplates.map((w) {
                      return _LikedTemplateRow(
                        name: w.name,
                        subtitle: '${w.category} · ${w.size.label}',
                        preview: TemplatePreview(template: w),
                        onTap: () => Navigator.push(
                          context,
                          SoftPageRoute(builder: (_) => WidgetDetailsScreen(template: w)),
                        ),
                      );
                    }),
                  ],
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  static void _openStudio(BuildContext context) {
    Navigator.push(
      context,
      SoftPageRoute(builder: (_) => WidgetStudioScreen(item: WidgetCatalog.byId('clock_digital'))),
    );
  }

  static void _editSaved(BuildContext context, WidgetCustomization saved) {
    final base = WidgetTemplates.maybeById(saved.templateId) ?? WidgetTemplates.all.first;
    Navigator.push(
      context,
      SoftPageRoute(builder: (_) => WidgetDetailsScreen(template: base, saved: saved)),
    );
  }

  static Future<void> _deleteSaved(BuildContext context, WidgetCustomization saved) async {
    HapticFeedback.selectionClick();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.paddingOf(ctx).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Remove this widget?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.3),
              ),
              const SizedBox(height: 8),
              Text(
                '${saved.name} leaves My widgets. Anything already on the home screen stays until you remove it there.',
                style: const TextStyle(color: GalleryColors.muted, height: 1.4, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: GalleryColors.text,
                        side: const BorderSide(color: Color(0xFFE4E4EA)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Keep'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFE5484D),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Remove'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (ok == true && context.mounted) {
      await AppScope.of(context).deleteSavedWidget(saved.id);
    }
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.widgets, required this.liked, required this.iconTitle});

  final int widgets;
  final int liked;
  final String? iconTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _StatCard(label: 'Widgets', value: '$widgets')),
        const SizedBox(width: 8),
        Expanded(child: _StatCard(label: 'Liked', value: '$liked')),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            label: 'Icons',
            value: iconTitle == null ? 'Off' : 'On',
            emphasize: iconTitle != null,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: emphasize ? GalleryColors.accentSoft : Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: emphasize ? GalleryColors.accent : GalleryColors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: GalleryColors.muted, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.3),
        ),
        const Spacer(),
        Text(
          '$count',
          style: const TextStyle(color: GalleryColors.muted, fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ],
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: _EmptyCard(
        icon: Icons.auto_awesome_rounded,
        title: 'This space is yours',
        body: 'Saved widgets, liked themes, and your icon style will gather here.',
        action: 'Create widget',
        onAction: onCreate,
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(color: GalleryColors.accentSoft, shape: BoxShape.circle),
            child: Icon(icon, color: GalleryColors.accent),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: GalleryColors.muted, height: 1.45, fontSize: 13.5),
          ),
          if (action != null && onAction != null) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: GalleryColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(action!),
            ),
          ],
        ],
      ),
    );
  }
}

class _SavedWidgetCard extends StatelessWidget {
  const _SavedWidgetCard({required this.saved, required this.onEdit, required this.onDelete});

  final WidgetCustomization saved;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final base = WidgetTemplates.maybeById(saved.templateId) ?? WidgetTemplates.all.first;
    final preview = saved.toPreviewTemplate(base);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEdit,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4))],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
              child: Row(
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F5F7),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: WidgetPreviewRenderer(
                      template: preview,
                      customization: saved.config,
                      photoPath: saved.selectedImage,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          saved.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.2),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _Pill(saved.widgetType),
                            _Pill(saved.widgetSize.label),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tap to edit',
                          style: TextStyle(color: GalleryColors.muted, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'More',
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Remove', style: TextStyle(color: Color(0xFFE5484D))),
                      ),
                    ],
                    icon: const Icon(Icons.more_horiz_rounded, color: GalleryColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: GalleryColors.accentSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(color: GalleryColors.accent, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _LikedPackRow extends StatelessWidget {
  const _LikedPackRow({required this.item, required this.onTap});

  final ContentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PressScale(
        onTap: onTap,
        child: Container(
          height: 108,
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 12, offset: Offset(0, 4))],
          ),
          child: Row(
            children: [
              Expanded(child: IconPackPreview(item: item)),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: GalleryColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _LikedTemplateRow extends StatelessWidget {
  const _LikedTemplateRow({
    required this.name,
    required this.subtitle,
    required this.preview,
    required this.onTap,
  });

  final String name;
  final String subtitle;
  final Widget preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            child: Row(
              children: [
                SizedBox(width: 72, height: 64, child: preview),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      const SizedBox(height: 3),
                      Text(subtitle, style: const TextStyle(color: GalleryColors.muted, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: GalleryColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveStyleCard extends StatelessWidget {
  const _ActiveStyleCard({required this.title, required this.onChange});

  final String title;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onChange,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: GalleryColors.accentSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.apps_rounded, color: GalleryColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Home icon style',
                      style: TextStyle(fontSize: 12, color: GalleryColors.muted, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onChange,
                child: const Text('Change'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
