import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/catalog.dart';
import '../data/widget_templates.dart';
import '../models/models.dart';
import '../models/widget_customization.dart';
import '../models/widget_template.dart';
import '../services/local_media_store.dart';
import '../services/native_bridge.dart';
import '../state/app_controller.dart';
import '../ui/customize/color_sheet.dart';
import '../ui/gallery/gallery_theme.dart';
import '../ui/gallery/gallery_tile.dart';
import '../ui/gallery/widget_faces.dart';
import '../ui/top_toast.dart';
import '../ui/widget_templates/style_kit.dart';
import '../ui/widget_templates/template_preview.dart';
import 'photo_crop_screen.dart';

class WidgetDetailsScreen extends StatefulWidget {
  const WidgetDetailsScreen({super.key, required this.template, this.saved});

  final WidgetTemplate template;
  final WidgetCustomization? saved;

  @override
  State<WidgetDetailsScreen> createState() => _WidgetDetailsScreenState();
}

class _WidgetDetailsScreenState extends State<WidgetDetailsScreen> {
  late GlassConfig _config;
  late TemplateSize _size;
  late String _name;
  late String _widgetId;
  late String _savedId;
  String? _photoPath;
  List<String> _slides = const [];
  String? _shortcutPackage;
  bool _busy = false;
  bool _saving = false;
  int _batteryPercent = 76;
  bool _charging = false;

  WidgetTemplate get template => widget.template;
  WidgetItem get item {
    try {
      return WidgetCatalog.byId(_widgetId);
    } catch (_) {
      return WidgetCatalog.byId(template.widgetId);
    }
  }

  @override
  void initState() {
    super.initState();
    final saved = widget.saved;
    _config = saved?.config ?? template.configuration;
    _size = saved?.widgetSize ?? template.size;
    _name = saved?.name ?? template.name;
    _widgetId = saved?.widgetId ?? template.widgetId;
    _savedId = saved?.id ?? 'w_${DateTime.now().millisecondsSinceEpoch}';
    _photoPath = saved?.selectedImage;
    _slides = saved?.slides ?? const [];
    _shortcutPackage = saved?.shortcutPackage;
    _loadBattery();
  }

  Future<void> _loadBattery() async {
    if (template.category != 'Battery') return;
    final info = await NativeBridge.battery();
    if (!mounted) return;
    setState(() {
      _batteryPercent = info.percent;
      _charging = info.charging;
    });
  }

  WidgetCustomization _snapshot() {
    return WidgetCustomization(
      id: _savedId,
      templateId: template.id,
      widgetId: _widgetId,
      name: _name,
      widgetType: template.category,
      widgetSize: _size,
      config: _config.copyWith(sizeKey: _size.key, fontSize: StudioLook.fontFor(_size.key)),
      selectedImage: _photoPath,
      slides: _slides,
      shortcutPackage: _shortcutPackage,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> _save({bool silent = false}) async {
    setState(() => _saving = true);
    try {
      await AppScope.of(context).upsertSavedWidget(_snapshot());
      if (!mounted || silent) return;
      TopToast.show(context, message: 'Saved to My Widgets.');
    } catch (_) {
      if (!mounted) return;
      TopToast.show(context, message: 'Could not save this widget.', success: false);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      final app = AppScope.of(context);
      if (item.category == WidgetCategory.shortcuts && (_shortcutPackage == null || _shortcutPackage!.isEmpty)) {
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
              final appItem = apps[index];
              return GalleryTile(
                title: appItem.label,
                subtitle: appItem.packageName,
                onTap: () => Navigator.pop(context, appItem),
              );
            },
          ),
        );
        if (selected == null) return;
        _shortcutPackage = selected.packageName;
      }
      if (item.id == 'calendar_events') {
        await NativeBridge.requestCalendar();
      }
      await _save(silent: true);
      if (!mounted) return;
      final custom = _snapshot();
      final payload = custom.toAndroidPayload();
      await app.saveConfig(item.id, custom.config);
      await app.storage.savePending(item.id, payload);
      final pinned = await NativeBridge.pinWidget(item.id, payload);
      if (!mounted) return;
      TopToast.show(
        context,
        message: pinned
            ? 'Add $_name on the next screen.'
            : 'Long-press Home, then Widgets → Lustre to add it.',
        success: pinned,
      );
    } on Exception catch (e) {
      if (!mounted) return;
      TopToast.show(context, message: _friendlyError(e), success: false);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendlyError(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('permission')) return 'Permission is needed to finish this.';
    if (text.contains('unsupported')) return 'This launcher cannot pin widgets from the app.';
    return 'Could not add the home screen widget.';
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

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      if (item.id == 'photo_slideshow') {
        final files = await picker.pickMultiImage(maxWidth: 1280, imageQuality: 82);
        if (files.isEmpty || !mounted) return;
        final paths = <String>[];
        for (final file in files.take(8)) {
          final stored = await LocalMediaStore.persistFile(file.path);
          if (stored != null) paths.add(stored);
        }
        if (paths.isEmpty) {
          if (mounted) TopToast.show(context, message: 'Those photos could not be used.', success: false);
          return;
        }
        setState(() {
          _slides = paths;
          _photoPath = paths.first;
        });
        return;
      }
      final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, maxHeight: 1600, imageQuality: 82);
      if (file == null || !mounted) return;
      final cropped = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (_) => PhotoCropScreen(path: file.path)),
      );
      if (!mounted) return;
      final stored = await LocalMediaStore.persistFile(cropped ?? file.path);
      if (stored == null) {
        if (!mounted) return;
        TopToast.show(context, message: 'That image could not be opened.', success: false);
        return;
      }
      setState(() => _photoPath = stored);
    } catch (_) {
      if (!mounted) return;
      TopToast.show(context, message: 'Photo picker is unavailable right now.', success: false);
    }
  }

  Future<void> _editColor(String label, Color current, GlassConfig Function(Color) apply) async {
    final next = await showColorSheet(context, current: current, title: label);
    if (next == null || !mounted) return;
    setState(() => _config = apply(next));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final loved = app.isFavorite(template.id);
    final preview = template.copyWith(
      size: _size,
      configuration: _config.copyWith(sizeKey: _size.key, fontSize: StudioLook.fontFor(_size.key)),
    );
    final clock = template.isClockLike;
    final usesIcon = templateUsesIcon(template.category, template.previewType);
    final transparencyPct = ((1 - _config.backgroundOpacity.clamp(0, 1)) * 100).round();

    return Scaffold(
      backgroundColor: GalleryColors.bg,
      appBar: AppBar(
        backgroundColor: GalleryColors.bg,
        foregroundColor: GalleryColors.text,
        title: const Text('Customize'),
        actions: [
          IconButton(
            tooltip: loved ? 'Remove favorite' : 'Favorite',
            onPressed: () => app.toggleFavorite(template.id),
            icon: Icon(loved ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: loved ? const Color(0xFFFF5A7A) : GalleryColors.text),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              children: [
                Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width *
                          (_size == TemplateSize.small ? 0.58 : _size == TemplateSize.large ? 0.92 : 0.82),
                    ),
                    child: AspectRatio(
                      aspectRatio: _size.previewAspect,
                      child: WidgetPreviewRenderer(
                        template: preview,
                        customization: preview.configuration,
                        photoPath: _photoPath,
                        batteryPercent: _batteryPercent,
                        charging: _charging,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(_name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                const SizedBox(height: 6),
                Text(
                  '${template.category}  ·  ${_size.label}  ·  ${_size == TemplateSize.small ? '2×2' : _size == TemplateSize.large ? '4×4' : '4×2'}',
                  style: const TextStyle(color: GalleryColors.muted, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 18),
                _Card(
                  title: 'Appearance',
                  child: Column(
                    children: [
                      _Row(
                        label: 'Name',
                        child: _ValueButton(
                          value: _name,
                          onTap: () async {
                            final next = await _promptName();
                            if (next != null && next.trim().isNotEmpty) setState(() => _name = next.trim());
                          },
                        ),
                      ),
                      _Row(
                        label: 'Background',
                        child: _Segmented(
                          values: const ['Solid', 'Gradient', 'Clear'],
                          selected: switch (_config.backgroundMode) {
                            'gradient' => 'Gradient',
                            'transparent' => 'Clear',
                            _ => 'Solid',
                          },
                          onSelect: (v) => setState(() {
                            _config = _config.copyWith(
                              backgroundMode: switch (v) {
                                'Gradient' => 'gradient',
                                'Clear' => 'transparent',
                                _ => 'solid',
                              },
                              style: v == 'Gradient' ? GlassStyle.gradient : _config.style,
                            );
                          }),
                        ),
                      ),
                      if (_config.backgroundMode == 'gradient')
                        _Row(
                          label: 'Direction',
                          child: _Segmented(
                            values: const ['Diag', 'Down', 'Side'],
                            selected: switch (_config.gradientDirection) {
                              'tb' => 'Down',
                              'lr' => 'Side',
                              _ => 'Diag',
                            },
                            onSelect: (v) => setState(() {
                              _config = _config.copyWith(
                                gradientDirection: switch (v) {
                                  'Down' => 'tb',
                                  'Side' => 'lr',
                                  _ => 'tlbr',
                                },
                              );
                            }),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Theme', style: TextStyle(color: GalleryColors.muted, fontWeight: FontWeight.w600, fontSize: 12)),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final theme in TemplateThemes.forCategory(template.category))
                            _Chip(
                              label: theme.$2,
                              selected: _config.selectedTheme == theme.$1,
                              onTap: () => setState(() => _config = theme.$3(_config)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                _Card(
                  title: 'Colors',
                  child: Column(
                    children: [
                      _ColorRow(label: 'Background', color: _config.glassColor, onTap: () => _editColor('Background', _config.glassColor, (c) => _config.copyWith(glassColor: c))),
                      if (_config.backgroundMode == 'gradient')
                        _ColorRow(label: 'Gradient end', color: _config.gradientEnd, onTap: () => _editColor('Gradient end', _config.gradientEnd, (c) => _config.copyWith(gradientEnd: c))),
                      _ColorRow(label: 'Text', color: _config.textColor, onTap: () => _editColor('Text', _config.textColor, (c) => _config.copyWith(textColor: c))),
                      _ColorRow(label: 'Accent', color: _config.accentColor, onTap: () => _editColor('Accent', _config.accentColor, (c) => _config.copyWith(accentColor: c))),
                      _ColorRow(label: 'Secondary', color: _config.secondaryColor, onTap: () => _editColor('Secondary', _config.secondaryColor, (c) => _config.copyWith(secondaryColor: c))),
                      if (usesIcon)
                        _ColorRow(label: 'Icon', color: _config.accentColor, onTap: () => _editColor('Icon', _config.accentColor, (c) => _config.copyWith(accentColor: c))),
                    ],
                  ),
                ),
                if (usesIcon)
                  _Card(
                    title: 'Icon',
                    child: _Row(
                      label: 'Symbol',
                      child: _ValueButton(
                        value: _config.iconName,
                        onTap: () async {
                          final next = await showIconSheet(context, current: _config.iconName);
                          if (next != null) setState(() => _config = _config.copyWith(iconName: next));
                        },
                      ),
                    ),
                  ),
                _Card(
                  title: 'Font',
                  child: _Row(
                    label: 'Style',
                    child: _Segmented(
                      values: const ['Aa', 'B', 'L', 'M', 'D'],
                      selected: switch (_config.fontStyle) {
                        'bold' => 'B',
                        'light' => 'L',
                        'mono' => 'M',
                        'digital' => 'D',
                        _ => 'Aa',
                      },
                      onSelect: (v) => setState(() {
                        _config = _config.copyWith(
                          fontStyle: switch (v) {
                            'B' => 'bold',
                            'L' => 'light',
                            'M' => 'mono',
                            'D' => 'digital',
                            _ => 'normal',
                          },
                        );
                      }),
                    ),
                  ),
                ),
                _Card(
                  title: 'Layout',
                  child: Column(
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
                      if (clock)
                        _SwitchRow(
                          label: 'Show seconds',
                          value: _config.showSeconds,
                          onChanged: (v) => setState(() => _config = _config.copyWith(showSeconds: v)),
                        ),
                      if (clock)
                        _SwitchRow(
                          label: 'Show date',
                          value: _config.showDate,
                          onChanged: (v) => setState(() => _config = _config.copyWith(showDate: v)),
                        ),
                      if (clock && _config.showDate)
                        _Row(
                          label: 'Date format',
                          child: _Segmented(
                            values: const ['Short', 'Day', 'Full'],
                            selected: _config.dateFormat == 'EEEE' ? 'Day' : _config.dateFormat == 'EEEE, MMMM d' ? 'Full' : 'Short',
                            onSelect: (v) => setState(() {
                              _config = _config.copyWith(
                                dateFormat: switch (v) {
                                  'Day' => 'EEEE',
                                  'Full' => 'EEEE, MMMM d',
                                  _ => 'EEE d MMM',
                                },
                              );
                            }),
                          ),
                        ),
                      if (template.category == 'Calendar') ...[
                        _Row(
                          label: 'Layout',
                          child: _Segmented(
                            values: const ['Day', 'Month', 'Agenda'],
                            selected: _widgetId == 'calendar_month'
                                ? 'Month'
                                : _widgetId == 'calendar_events'
                                    ? 'Agenda'
                                    : 'Day',
                            onSelect: (v) => setState(() {
                              _widgetId = switch (v) {
                                'Month' => 'calendar_month',
                                'Agenda' => 'calendar_events',
                                _ => 'calendar_date',
                              };
                              _config = _config.copyWith(
                                selectedLayout: switch (v) {
                                  'Month' => 'month',
                                  'Agenda' => 'agenda',
                                  _ => 'day',
                                },
                              );
                            }),
                          ),
                        ),
                        _SwitchRow(
                          label: 'Show month',
                          value: _config.showMonth,
                          onChanged: (v) => setState(() => _config = _config.copyWith(showMonth: v)),
                        ),
                        _SwitchRow(
                          label: 'Show weekday',
                          value: _config.showWeekday,
                          onChanged: (v) => setState(() => _config = _config.copyWith(showWeekday: v)),
                        ),
                      ],
                      if (template.category == 'Battery') ...[
                        _Row(
                          label: 'Style',
                          child: _Segmented(
                            values: const ['Ring', 'Bar', 'Number'],
                            selected: _config.selectedLayout == 'linear'
                                ? 'Bar'
                                : (_config.selectedLayout == 'circular' || template.previewType == 'batRing' || template.previewType == 'batGreen')
                                    ? 'Ring'
                                    : 'Number',
                            onSelect: (v) => setState(() {
                              _config = _config.copyWith(
                                selectedLayout: switch (v) {
                                  'Ring' => 'circular',
                                  'Bar' => 'linear',
                                  _ => 'number',
                                },
                              );
                              _widgetId = switch (v) {
                                'Ring' => 'battery_circular',
                                _ => template.widgetId == 'battery_status' && v == 'Number' ? 'battery_status' : 'battery_percent',
                              };
                            }),
                          ),
                        ),
                        _SwitchRow(
                          label: 'Show percentage',
                          value: _config.showPercent,
                          onChanged: (v) => setState(() => _config = _config.copyWith(showPercent: v)),
                        ),
                        _SwitchRow(
                          label: 'Show charging',
                          value: _config.showCharging,
                          onChanged: (v) => setState(() => _config = _config.copyWith(showCharging: v)),
                        ),
                      ],
                      if (template.category == 'Photo') ...[
                        _Row(
                          label: 'Photo',
                          child: _ValueButton(value: _photoPath == null ? 'Choose' : 'Change', onTap: _pickPhoto),
                        ),
                        _Row(
                          label: 'Frame',
                          child: _Segmented(
                            values: const ['Round', 'Soft', 'Square'],
                            selected: switch (_config.frameStyle) {
                              'circle' => 'Round',
                              'square' => 'Square',
                              _ => 'Soft',
                            },
                            onSelect: (v) => setState(() {
                              _config = _config.copyWith(
                                frameStyle: switch (v) {
                                  'Round' => 'circle',
                                  'Square' => 'square',
                                  _ => 'rounded',
                                },
                              );
                            }),
                          ),
                        ),
                        _Row(
                          label: 'Position',
                          child: _Segmented(
                            values: const ['Center', 'Top', 'Fill'],
                            selected: switch (_config.photoAlignment) {
                              'top' => 'Top',
                              'fill' => 'Fill',
                              _ => 'Center',
                            },
                            onSelect: (v) => setState(() {
                              _config = _config.copyWith(
                                photoAlignment: switch (v) {
                                  'Top' => 'top',
                                  'Fill' => 'fill',
                                  _ => 'center',
                                },
                              );
                            }),
                          ),
                        ),
                        _ColorRow(
                          label: 'Overlay',
                          color: _config.overlayColor.a == 0 ? const Color(0x33000000) : _config.overlayColor,
                          onTap: () => _editColor('Overlay', _config.overlayColor.a == 0 ? const Color(0x66000000) : _config.overlayColor, (c) => _config.copyWith(overlayColor: c.withValues(alpha: 0.35))),
                        ),
                      ],
                    ],
                  ),
                ),
                _Card(
                  title: 'Size',
                  child: _Row(
                    label: 'Home size',
                    child: _Segmented(
                      values: const ['S', 'M', 'L'],
                      selected: _size.key.toUpperCase(),
                      onSelect: (v) => setState(() => _size = switch (v) {
                            'S' => TemplateSize.small,
                            'L' => TemplateSize.large,
                            _ => TemplateSize.medium,
                          }),
                    ),
                  ),
                ),
                _Card(
                  title: 'Transparency',
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('Transparency', style: TextStyle(fontWeight: FontWeight.w600)),
                          const Spacer(),
                          Text('$transparencyPct%', style: const TextStyle(color: GalleryColors.accent, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: GalleryColors.accent,
                          inactiveTrackColor: const Color(0xFFEDE7FF),
                          thumbColor: GalleryColors.accent,
                        ),
                        child: Slider(
                          value: transparencyPct.toDouble().clamp(0, 100),
                          max: 100,
                          onChanged: (v) => setState(() {
                            _config = _config.copyWith(backgroundOpacity: (1 - v / 100).clamp(0.0, 1.0));
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => _save(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: GalleryColors.text,
                        side: const BorderSide(color: Color(0xFFE4E4EA)),
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      child: Text(_saving ? 'Saving…' : 'Save', style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _busy ? null : _add,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1C1C22),
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      child: Text(_busy ? 'Adding…' : 'Add Widget', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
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

  Future<String?> _promptName() async {
    final controller = TextEditingController(text: _name);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Widget name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'My clock'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Done')),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          child,
        ],
      ),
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
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
          child,
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
          Switch(value: value, activeThumbColor: GalleryColors.accent, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow({required this.label, required this.color, required this.onTap});

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE4E4EA)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? GalleryColors.accentSoft : const Color(0xFFF4F5F7),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? GalleryColors.accent : GalleryColors.text,
            ),
          ),
        ),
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
              Text(value, style: const TextStyle(color: GalleryColors.accent, fontWeight: FontWeight.w700, fontSize: 15)),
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: value == selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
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
