import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/catalog.dart';
import '../models/content_models.dart';
import '../models/models.dart';
import '../services/native_bridge.dart';
import '../state/app_controller.dart';
import '../ui/gallery/gallery_theme.dart';
import '../ui/gallery/gallery_tile.dart';
import '../ui/gallery/widget_faces.dart';
import '../ui/top_toast.dart';
import '../ui/widget_preview.dart';

class WidgetStudioScreen extends StatefulWidget {
  const WidgetStudioScreen({super.key, required this.item, this.content});

  final WidgetItem item;
  final ContentItem? content;

  static WidgetItem resolve(ContentItem content) {
    final id = content.widgetId;
    if (id != null) {
      try {
        return WidgetCatalog.byId(id);
      } catch (_) {}
    }
    final key = content.category.toLowerCase();
    if (key.contains('clock') || key.contains('weather')) return WidgetCatalog.byId('clock_digital');
    if (key.contains('calendar')) return WidgetCatalog.byId('calendar_date');
    if (key.contains('battery')) return WidgetCatalog.byId('battery_circular');
    if (key.contains('photo') || key.contains('gif')) return WidgetCatalog.byId('photo_glass');
    if (key.contains('music')) return WidgetCatalog.byId('music_glass');
    return WidgetCatalog.byId('clock_digital');
  }

  @override
  State<WidgetStudioScreen> createState() => _WidgetStudioScreenState();
}

class _WidgetStudioScreenState extends State<WidgetStudioScreen> {
  late List<WidgetItem> _templates;
  late PageController _pages;
  late int _index;
  late GlassConfig _config;
  String? _photoPath;
  String? _appLabel;
  bool _busy = false;

  WidgetItem get current => _templates[_index];

  @override
  void initState() {
    super.initState();
    _templates = WidgetCatalog.byCategory(widget.item.category);
    if (_templates.isEmpty) _templates = [widget.item];
    _index = _templates.indexWhere((e) => e.id == widget.item.id).clamp(0, _templates.length - 1);
    _pages = PageController(initialPage: _index);
    _config = StudioLook.forItem(current, GlassConfig.forStyle(current.defaultStyle).copyWith(sizeKey: 'm', time24: true, city: 'Karachi', cityTz: 'Asia/Karachi', backgroundOpacity: 1));
    WidgetsBinding.instance.addPostFrameCallback((_) => _hydrate());
  }

  Future<void> _hydrate() async {
    final app = AppScope.of(context);
    final stored = app.configFor(current);
    _photoPath = app.storage.photoPath(current.id);
    setState(() {
      _config = StudioLook.forItem(
        current,
        stored.copyWith(
          time24: stored.time24,
          sizeKey: stored.sizeKey,
          city: stored.city.isEmpty ? 'Karachi' : stored.city,
          cityTz: stored.cityTz.isEmpty ? 'Asia/Karachi' : stored.cityTz,
          backgroundOpacity: stored.backgroundOpacity,
          fontSize: StudioLook.fontFor(stored.sizeKey),
        ),
      );
    });
  }

  Future<void> _onPage(int index) async {
    setState(() => _index = index);
    await _hydrate();
  }

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      final app = AppScope.of(context);
      if (current.category == WidgetCategory.photo) {
        final picker = ImagePicker();
        if (current.id == 'photo_slideshow') {
          final files = await picker.pickMultiImage();
          if (files.isNotEmpty) {
            await app.storage.setSlideshowPaths(current.id, files.map((e) => e.path).toList());
            _photoPath = files.first.path;
          }
        } else {
          final file = await picker.pickImage(source: ImageSource.gallery);
          if (file != null) {
            await app.storage.setPhotoPath(current.id, file.path);
            _photoPath = file.path;
          }
        }
      }
      if (current.category == WidgetCategory.shortcuts) {
        final apps = await NativeBridge.installedApps();
        if (!mounted) return;
        if (apps.isEmpty) {
          TopToast.show(context, message: 'No launchable apps were found.', success: false);
          return;
        }
        final selected = await showModalBottomSheet<InstalledApp>(
          context: context,
          backgroundColor: Colors.white,
          showDragHandle: true,
          builder: (context) => ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            itemCount: apps.length,
            itemBuilder: (context, index) {
              final item = apps[index];
              return GalleryTile(
                title: item.label,
                subtitle: item.packageName,
                onTap: () => Navigator.pop(context, item),
              );
            },
          ),
        );
        if (selected != null) {
          await app.storage.setShortcutPackage(current.id, selected.packageName);
          _appLabel = selected.label;
        }
      }
      if (current.id == 'calendar_events') {
        await NativeBridge.requestCalendar();
      }
      if (!mounted) return;
      await app.saveConfig(current.id, _config);
      await app.storage.savePending(current.id, {
        'photo': app.storage.photoPath(current.id),
        'slides': app.storage.slideshowPaths(current.id),
        'package': app.storage.shortcutPackage(current.id),
      });
      final pinned = await NativeBridge.pinWidget(current.id, {
        ..._config.toJson(),
        'photo': app.storage.photoPath(current.id),
        'slides': app.storage.slideshowPaths(current.id),
        'package': app.storage.shortcutPackage(current.id),
      });
      if (!mounted) return;
      TopToast.show(
        context,
        message: pinned
            ? 'Add ${current.name} on the next screen.'
            : 'Long-press Home, then Widgets → Lustre to add it.',
        success: pinned,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickCity() async {
    final picked = await showModalBottomSheet<(String, String)>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (context) {
        final current = WidgetCities.options.any((e) => e.$1 == _config.city) ? _config.city : 'Local';
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          children: [
            for (final city in WidgetCities.options)
              GalleryTile(
                title: city.$1,
                trailing: city.$1 == current
                    ? const Icon(Icons.check_rounded, color: GalleryColors.accent)
                    : const SizedBox.shrink(),
                onTap: () => Navigator.pop(context, city),
              ),
          ],
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() => _config = _config.copyWith(city: picked.$1, cityTz: picked.$2));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clock = current.category == WidgetCategory.clock;

    return Scaffold(
      backgroundColor: GalleryColors.bg,
      appBar: AppBar(
        backgroundColor: GalleryColors.bg,
        foregroundColor: GalleryColors.text,
        title: Text(current.category.label),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              onPageChanged: _onPage,
              itemCount: _templates.length,
              itemBuilder: (context, index) {
                final item = _templates[index];
                final config = index == _index ? _config : StudioLook.forItem(item, GlassConfig.forStyle(item.defaultStyle));
                return Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: StudioLook.previewWidth(config.sizeKey, MediaQuery.sizeOf(context).width - 44),
                      child: AspectRatio(
                        aspectRatio: item.sizes.any((s) => s.contains('1')) && !item.sizes.any((s) => s.contains('4 x 4'))
                            ? 2.4
                            : item.category == WidgetCategory.clock && config.look == 'led'
                                ? 2.35
                                : 1.7,
                        child: StreamBuilder(
                          stream: Stream.periodic(const Duration(seconds: 1)),
                          builder: (context, _) {
                            if (config.look == 'led' && item.category == WidgetCategory.clock) {
                              return LedClockFace(config: config);
                            }
                            return LivePreviewHost(
                              item: item,
                              config: config,
                              compact: true,
                              photoPath: _photoPath,
                              appLabel: _appLabel,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _Dots(count: _templates.length, index: _index),
          const SizedBox(height: 8),
          Flexible(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              children: [
                if (clock)
                  _Row(
                    label: 'City',
                    child: _ValueButton(
                      value: WidgetCities.options.any((e) => e.$1 == _config.city) ? _config.city : 'Local',
                      onTap: _pickCity,
                    ),
                  ),
                if (clock)
                  _Row(
                    label: 'Time format',
                    child: _Segmented(
                      values: const ['12H', '24H'],
                      selected: _config.time24 ? '24H' : '12H',
                      onSelect: (v) => setState(() => _config = _config.copyWith(time24: v == '24H')),
                    ),
                  ),
                _Row(
                  label: 'Size',
                  child: _Segmented(
                    values: const ['S', 'M', 'L'],
                    selected: _config.sizeKey.toUpperCase(),
                    onSelect: (v) => setState(() {
                      final key = v.toLowerCase();
                      _config = _config.copyWith(sizeKey: key, fontSize: StudioLook.fontFor(key));
                    }),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Transparency', style: TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text(
                      '${(_config.backgroundOpacity * 100).round()}%',
                      style: const TextStyle(color: GalleryColors.accent, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: GalleryColors.accent,
                    inactiveTrackColor: const Color(0xFFEDE7FF),
                    thumbColor: GalleryColors.accent,
                  ),
                  child: Slider(
                    value: _config.backgroundOpacity.clamp(0.15, 1),
                    min: 0.15,
                    max: 1,
                    onChanged: (v) => setState(() => _config = _config.copyWith(backgroundOpacity: v)),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _busy ? null : _add,
                  style: FilledButton.styleFrom(
                    backgroundColor: GalleryColors.text,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    _busy ? 'Adding…' : 'Add widget',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 18 : 10,
            height: 4,
            decoration: BoxDecoration(
              color: i == index ? GalleryColors.text : const Color(0xFFD8D8DE),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const Spacer(),
          child,
        ],
      ),
    );
  }
}

class _ValueButton extends StatelessWidget {
  const _ValueButton({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 2, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(color: GalleryColors.accent, fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const Icon(Icons.expand_more_rounded, color: GalleryColors.accent, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.values, required this.selected, required this.onSelect});

  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: const Color(0xFFEEEEF2), borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final value in values)
            GestureDetector(
              onTap: () => onSelect(value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: value == selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: value == selected ? GalleryColors.accent : GalleryColors.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
