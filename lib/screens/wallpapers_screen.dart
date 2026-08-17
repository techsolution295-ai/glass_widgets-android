import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/wallpapers.dart';
import '../models/models.dart';
import '../services/native_bridge.dart';
import '../services/wallpaper_render.dart';
import '../state/app_controller.dart';
import '../ui/glass.dart';
import '../ui/motion.dart';
import '../ui/top_toast.dart';

class WallpapersScreen extends StatefulWidget {
  const WallpapersScreen({super.key, this.standalone = false});

  final bool standalone;

  @override
  State<WallpapersScreen> createState() => _WallpapersScreenState();
}

class _WallpapersScreenState extends State<WallpapersScreen> {
  static const _all = 'All';
  String _category = _all;

  List<WallpaperItem> get _filtered {
    if (_category == _all) return WallpaperCatalog.items;
    return WallpaperCatalog.byCategory(_category);
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    final body = CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, widget.standalone ? 8 : 4, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.standalone) ...[
                  const Text(
                    'Wallpapers',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  'Anime · nature · aesthetic · glass papers',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.48),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                _CategoryTabs(
                  selected: _category,
                  labels: const [_all, ...WallpaperCatalog.categories],
                  onSelect: (label) => setState(() => _category = label),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      _category == _all ? 'All papers' : _category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${items.length}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.58,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = items[index];
                return FadeRise(
                  delay: Duration(milliseconds: 35 * index.clamp(0, 10)),
                  child: PressScale(
                    onTap: () => _open(item),
                    child: _PaperCard(item: item, onTap: () => _open(item)),
                  ),
                );
              },
              childCount: items.length,
            ),
          ),
        ),
      ],
    );

    if (!widget.standalone) return body;
    return MeshBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Wallpapers')),
        body: SafeArea(child: body),
      ),
    );
  }

  void _open(WallpaperItem item) {
    Navigator.push(
      context,
      SoftPageRoute(builder: (_) => WallpaperPreviewScreen(item: item)),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({
    required this.selected,
    required this.labels,
    required this.onSelect,
  });

  final String selected;
  final List<String> labels;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final label = labels[index];
          final isSelected = selected == label;
          return GestureDetector(
            onTap: () => onSelect(label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: isSelected
                    ? const Color(0xFF5EEAD4).withValues(alpha: 0.14)
                    : Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF5EEAD4).withValues(alpha: 0.7)
                      : Colors.white.withValues(alpha: 0.1),
                  width: isSelected ? 1.2 : 1,
                ),
              ),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: TextStyle(
                  color: isSelected ? const Color(0xFF5EEAD4) : Colors.white.withValues(alpha: 0.58),
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
                child: Text(label),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PaperCard extends StatelessWidget {
  const _PaperCard({required this.item, required this.onTap});

  final WallpaperItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          WallpaperArt(item: item),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.65),
                ],
                stops: const [0.45, 1],
              ),
            ),
          ),
          Positioned(
            left: 7,
            right: 7,
            bottom: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.hasAsset)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: Colors.black.withValues(alpha: 0.35),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                      ),
                      child: Text(
                        item.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.hasAsset ? 'Full image' : item.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kept for any external references.
class WallpaperThumb extends StatelessWidget {
  const WallpaperThumb({super.key, required this.item, this.width = 100, this.height = 140});

  final WallpaperItem item;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: _PaperCard(
        item: item,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WallpaperPreviewScreen(item: item)),
        ),
      ),
    );
  }
}

class WallpaperPreviewScreen extends StatefulWidget {
  const WallpaperPreviewScreen({
    super.key,
    required this.item,
    this.restoredAfterSet = false,
  });

  final WallpaperItem item;
  final bool restoredAfterSet;

  @override
  State<WallpaperPreviewScreen> createState() => _WallpaperPreviewScreenState();
}

class _WallpaperPreviewScreenState extends State<WallpaperPreviewScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.restoredAfterSet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        TopToast.show(
          context,
          message: 'Wallpaper applied to your home screen.',
          success: true,
        );
      });
    }
  }

  Future<Uint8List> _png() async {
    final image = await renderWallpaper(widget.item);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }

  Future<void> _setWallpaper() async {
    setState(() => _busy = true);
    final storage = AppScope.of(context).storage;
    try {
      // Persist so if MIUI recreates the Activity we reopen Wallpapers + this preview.
      await storage.markWallpaperResume(widget.item.id);
      final bytes = await _png();
      final success = await NativeBridge.setWallpaper(bytes);
      if (!mounted) return;
      if (success) {
        TopToast.show(context, message: 'Wallpaper applied to your home screen.', success: true);
        // If MIUI did not restart us, clear the resume marker so next launch stays clean.
        Future<void>.delayed(const Duration(seconds: 2), () {
          storage.consumeWallpaperResume();
        });
      } else {
        storage.consumeWallpaperResume();
        TopToast.show(context, message: 'Could not set wallpaper. Try again.', success: false);
      }
    } catch (_) {
      storage.consumeWallpaperResume();
      if (mounted) {
        TopToast.show(context, message: 'Could not set wallpaper. Try again.', success: false);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveWallpaper() async {
    setState(() => _busy = true);
    try {
      final bytes = await _png();
      final success = await NativeBridge.saveWallpaper(bytes, widget.item.name);
      if (!mounted) return;
      TopToast.show(
        context,
        message: success ? 'Saved to your gallery.' : 'Could not save wallpaper.',
        success: success,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: WallpaperArt(item: widget.item)),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.72),
                  ],
                  stops: const [0, 0.18, 0.55, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _RoundIconButton(
                        icon: Icons.close_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      Column(
                        children: [
                          Text(
                            widget.item.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.item.category,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const SizedBox(width: 42),
                    ],
                  ),
                  const Spacer(),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 14),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF5EEAD4)),
                      ),
                    ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white.withValues(alpha: 0.1),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: _ActionButton(
                                  label: 'Set wallpaper',
                                  filled: true,
                                  onTap: _busy ? null : _setWallpaper,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _ActionButton(
                                  label: 'Save',
                                  filled: false,
                                  onTap: _busy ? null : _saveWallpaper,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white.withValues(alpha: 0.12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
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
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: filled ? const Color(0xFF5EEAD4) : Colors.white.withValues(alpha: 0.08),
            border: filled ? null : Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: filled ? const Color(0xFF0B1220) : Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
