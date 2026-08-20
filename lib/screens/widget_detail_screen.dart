import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/models.dart';
import '../services/native_bridge.dart';
import '../state/app_controller.dart';
import '../ui/gallery/gallery_tile.dart';
import '../ui/glass.dart';
import '../ui/glass_icons.dart';
import '../ui/motion.dart';
import '../ui/top_toast.dart';
import '../ui/widget_preview.dart';
import 'customize_screen.dart';

class WidgetDetailScreen extends StatefulWidget {
  const WidgetDetailScreen({super.key, required this.item});

  final WidgetItem item;

  @override
  State<WidgetDetailScreen> createState() => _WidgetDetailScreenState();
}

class _WidgetDetailScreenState extends State<WidgetDetailScreen> {
  String? _photoPath;
  String? _appLabel;
  bool _busy = false;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final storage = AppScope.of(context).storage;
    _photoPath = storage.photoPath(widget.item.id);
  }

  Future<void> _favorite() => AppScope.of(context).toggleFavorite(widget.item.id);

  Future<void> _collectContent() async {
    final storage = AppScope.of(context).storage;
    if (widget.item.category == WidgetCategory.photo) {
      final picker = ImagePicker();
      if (widget.item.id == 'photo_slideshow') {
        final files = await picker.pickMultiImage();
        if (files.isNotEmpty) {
          await storage.setSlideshowPaths(widget.item.id, files.map((e) => e.path).toList());
          setState(() => _photoPath = files.first.path);
        }
      } else {
        final file = await picker.pickImage(source: ImageSource.gallery);
        if (file != null) {
          await storage.setPhotoPath(widget.item.id, file.path);
          setState(() => _photoPath = file.path);
        }
      }
    }
    if (widget.item.category == WidgetCategory.shortcuts) {
      final apps = await NativeBridge.installedApps();
      if (!mounted) return;
      if (apps.isEmpty) {
        TopToast.show(context, message: 'No launchable apps were found.', success: false);
        return;
      }
      final selected = await showModalBottomSheet<InstalledApp>(
        context: context,
        backgroundColor: const Color(0xFF121820),
        showDragHandle: true,
        builder: (context) {
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            itemCount: apps.length,
            itemBuilder: (context, index) {
              final app = apps[index];
              return GalleryTile(
                color: const Color(0xFF1A222C),
                foreground: Colors.white,
                muted: Colors.white.withValues(alpha: 0.45),
                title: app.label,
                subtitle: app.packageName,
                onTap: () => Navigator.pop(context, app),
              );
            },
          );
        },
      );
      if (selected != null) {
        await storage.setShortcutPackage(widget.item.id, selected.packageName);
        setState(() => _appLabel = selected.label);
      }
    }
    if (widget.item.id == 'calendar_events') {
      await NativeBridge.requestCalendar();
    }
  }

  Future<void> _addWidget() async {
    setState(() => _busy = true);
    try {
      await _collectContent();
      if (!mounted) return;
      final app = AppScope.of(context);
      final config = app.configFor(widget.item).toJson();
      await app.storage.savePending(widget.item.id, {
        'photo': app.storage.photoPath(widget.item.id),
        'slides': app.storage.slideshowPaths(widget.item.id),
        'package': app.storage.shortcutPackage(widget.item.id),
      });
      final pinned = await NativeBridge.pinWidget(widget.item.id, {
        ...config,
        'photo': app.storage.photoPath(widget.item.id),
        'slides': app.storage.slideshowPaths(widget.item.id),
        'package': app.storage.shortcutPackage(widget.item.id),
      });
      if (!mounted) return;
      TopToast.show(
        context,
        message: pinned
            ? 'Pick a home screen spot for ${widget.item.name}.'
            : 'Pinning unavailable. Long-press home screen and add from widgets.',
        success: pinned,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final item = widget.item;
    final favorite = app.isFavorite(item.id);

    return MeshBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 12, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10, right: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.category.label,
                              style: TextStyle(
                                color: const Color(0xFF5EEAD4).withValues(alpha: 0.9),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.name,
                              softWrap: true,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        await _favorite();
                        setState(() {});
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                        ),
                        child: Center(
                          child: GlassIcon(
                            favorite ? GlassGlyph.heartFilled : GlassGlyph.heart,
                            size: 18,
                            color: favorite ? const Color(0xFFFF7A9A) : Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 240,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white.withValues(alpha: 0.05),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                        ),
                        child: Hero(
                          tag: 'preview_${item.id}',
                          child: Material(
                            color: Colors.transparent,
                            child: LivePreviewHost(
                              item: item,
                              config: app.configFor(item),
                              photoPath: _photoPath,
                              appLabel: _appLabel,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.white.withValues(alpha: 0.07),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'About',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.description,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.62),
                                  fontSize: 13.5,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Sizes',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: item.sizes.map((size) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: const Color(0xFF5EEAD4).withValues(alpha: 0.12),
                                      border: Border.all(
                                        color: const Color(0xFF5EEAD4).withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Text(
                                      size,
                                      style: const TextStyle(
                                        color: Color(0xFF5EEAD4),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _DetailAction(
                        label: 'Customize',
                        filled: false,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            SoftPageRoute(builder: (_) => CustomizeScreen(item: item)),
                          );
                          setState(() {});
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DetailAction(
                        label: _busy ? 'Adding…' : 'Add widget',
                        filled: true,
                        onTap: _busy ? null : _addWidget,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailAction extends StatelessWidget {
  const _DetailAction({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: onTap == null ? 0.5 : 1,
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: filled ? const Color(0xFF5EEAD4) : Colors.white.withValues(alpha: 0.08),
            border: filled ? null : Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: filled ? const Color(0xFF0B1220) : Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
