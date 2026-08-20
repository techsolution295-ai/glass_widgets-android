import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/content_models.dart';
import '../state/app_controller.dart';
import '../ui/gallery/gallery_theme.dart';
import '../ui/gallery/icon_pack_card.dart';
import '../ui/gallery/network_thumb.dart';
import '../ui/gallery/phone_home_preview.dart';
import '../ui/motion.dart';
import '../ui/top_toast.dart';
import 'apply_icons_screen.dart';
import 'widget_studio_screen.dart';

class ContentDetailScreen extends StatefulWidget {
  const ContentDetailScreen({super.key, required this.item});

  final ContentItem item;

  @override
  State<ContentDetailScreen> createState() => _ContentDetailScreenState();
}

class _ContentDetailScreenState extends State<ContentDetailScreen> {
  double _progress = 0;
  bool _busy = false;

  ContentItem get item => widget.item;

  Future<void> _download() async {
    if (item.type == ContentType.icon) return;
    setState(() {
      _busy = true;
      _progress = 0.05;
    });
    final result = await AppScope.of(context).downloads.saveItem(
      item,
      onProgress: (p) {
        if (mounted) setState(() => _progress = p);
      },
    );
    if (!mounted) return;
    setState(() => _busy = false);
    TopToast.show(context, message: result.message, success: result.success);
  }

  Future<void> _setWallpaper() async {
    setState(() {
      _busy = true;
      _progress = 0.05;
    });
    final app = AppScope.of(context);
    await app.storage.markWallpaperResume(item.id);
    final result = await app.downloads.setWallpaper(
      item,
      onProgress: (p) {
        if (mounted) setState(() => _progress = p);
      },
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!result.success) app.storage.consumeWallpaperResume();
    TopToast.show(context, message: result.message, success: result.success);
    return;
  }

  Future<void> _applyLook() async {
    await _setWallpaper();
    if (!mounted) return;
    await Navigator.push(
      context,
      SoftPageRoute(builder: (_) => ApplyIconsScreen(pack: item)),
    );
  }

  void _applyIcons() {
    Navigator.push(
      context,
      SoftPageRoute(builder: (_) => ApplyIconsScreen(pack: item)),
    );
  }

  void _openWidget() {
    if (item.widgetId == null) return;
    try {
      final widgetItem = WidgetCatalog.byId(item.widgetId!);
      Navigator.push(
        context,
        SoftPageRoute(builder: (_) => WidgetStudioScreen(item: widgetItem, content: item)),
      );
    } catch (_) {
      TopToast.show(context, message: 'That widget is not installed in this build.', success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final liked = app.isFavorite(item.id);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: switch (item.type) {
              ContentType.theme || ContentType.wallpaper => NetworkThumb(
                  url: item.fullImage,
                  memCacheWidth: 1080,
                  memCacheHeight: 1920,
                ),
              ContentType.icon => ColoredBox(
                  color: const Color(0xFFF4F5F7),
                  child: Align(
                    alignment: Alignment.center,
                    child: IconPackCard(item: item, onTap: () {}),
                  ),
                ),
              ContentType.widget => NetworkThumb(url: item.fullImage, memCacheWidth: 1080, memCacheHeight: 1920),
            },
          ),
          if (item.type == ContentType.theme)
            Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(48, 72, 48, 160),
                child: AspectRatio(
                  aspectRatio: 0.56,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 28)],
                    ),
                    child: PhoneHomePreview(item: item, showLive: false),
                  ),
                ),
              ),
            ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x66000000), Color(0x00000000), Color(0xCC000000)],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _CircleBtn(icon: Icons.close_rounded, onTap: () => Navigator.pop(context)),
                      const Spacer(),
                      _CircleBtn(
                        icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: liked ? const Color(0xFFFF6B8A) : Colors.white,
                        onTap: () => app.toggleFavorite(item.id),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item.title,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (item.type != ContentType.icon)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${item.category} · ${item.author}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                      ),
                    ),
                  if (_busy) ...[
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: _progress.clamp(0.05, 1),
                      color: GalleryColors.accent,
                      backgroundColor: Colors.white24,
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (item.type == ContentType.theme)
                        Expanded(
                          child: _Action(
                            label: 'Apply this look',
                            filled: true,
                            onTap: _busy ? null : _applyLook,
                          ),
                        ),
                      if (item.type == ContentType.wallpaper)
                        Expanded(
                          child: _Action(label: 'Set wallpaper', filled: true, onTap: _busy ? null : _setWallpaper),
                        ),
                      if (item.type == ContentType.widget && item.widgetId != null)
                        Expanded(
                          child: _Action(label: 'Add this widget', filled: true, onTap: _openWidget),
                        ),
                      if (item.type == ContentType.icon)
                        Expanded(
                          child: _Action(label: 'Apply to Home', filled: true, onTap: _applyIcons),
                        ),
                      if (item.type != ContentType.icon) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Action(label: 'Download', filled: false, onTap: _busy ? null : _download),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.onTap, this.color = Colors.white});

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
        child: Icon(icon, color: color),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.filled, required this.onTap});

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.5 : 1,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? GalleryColors.accent : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
