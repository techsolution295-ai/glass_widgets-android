import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/content_models.dart';
import '../services/native_bridge.dart';
import '../state/app_controller.dart';
import '../ui/gallery/gallery_theme.dart';
import '../ui/gallery/pack_style.dart';
import '../ui/gallery/styled_app_icon.dart';
import '../ui/top_toast.dart';

class ApplyIconsScreen extends StatefulWidget {
  const ApplyIconsScreen({super.key, required this.pack});

  final ContentItem pack;

  @override
  State<ApplyIconsScreen> createState() => _ApplyIconsScreenState();
}

class _ApplyIconsScreenState extends State<ApplyIconsScreen> {
  final Set<String> _selected = {};
  bool _loading = true;
  bool _busy = false;
  int _done = 0;
  int _total = 0;
  String? _error;
  bool _xiaomi = false;
  bool _pinWidgets = false;

  ContentItem get pack => widget.pack;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final app = AppScope.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final caps = await NativeBridge.iconApplyCapabilities();
      await app.ensureInstalledApps(iconLimit: 512);
      final apps = app.installedApps;
      _selected
        ..clear()
        ..addAll(apps.take(8).map((e) => e.packageName));
      if (mounted) {
        setState(() {
          _loading = false;
          _xiaomi = caps['xiaomi'] == true;
          _pinWidgets = caps['pinWidgets'] == true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Could not read installed apps.';
        });
      }
    }
  }

  Future<void> _apply({required bool asWidget}) async {
    final app = AppScope.of(context);
    final chosen = app.installedApps.where((e) => _selected.contains(e.packageName)).toList();
    if (chosen.isEmpty) {
      TopToast.show(context, message: 'Select at least one app.', success: false);
      return;
    }

    final go = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _ApplySheet(
        xiaomi: _xiaomi,
        asWidget: asWidget,
        count: chosen.length,
        onOpenSettings: () => NativeBridge.openHomeShortcutPermission(),
      ),
    );
    if (go != true || !mounted) return;

    setState(() {
      _busy = true;
      _done = 0;
      _total = chosen.length;
    });

    var applied = 0;
    for (var i = 0; i < chosen.length; i++) {
      final target = chosen[i];
      try {
        final png = await IconStyleRenderer.renderPng(
          pack: pack,
          index: i,
          appIcon: target.iconBytes,
        );
        final ok = await NativeBridge.applyThemedIcon(
          packageName: target.packageName,
          label: target.label,
          activity: target.activity,
          iconPng: Uint8List.fromList(png),
          preferWidget: asWidget,
        );
        if (ok) applied++;
      } catch (_) {}
      if (mounted) setState(() => _done = i + 1);
      await Future<void>.delayed(Duration(milliseconds: asWidget || _xiaomi ? 1100 : 220));
    }

    await app.setAppliedIconPack(id: pack.id, title: pack.title);
    if (!mounted) return;
    setState(() => _busy = false);
    await _showResult(applied: applied, asWidget: asWidget);
  }

  Future<void> _showResult({required int applied, required bool asWidget}) async {
    if (!mounted) return;
    final action = await showModalBottomSheet<_ResultAction>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _ResultSheet(
        applied: applied,
        total: _total,
        xiaomi: _xiaomi,
        showWidgets: _pinWidgets && !asWidget && applied == 0,
      ),
    );
    if (!mounted) return;
    if (action == _ResultAction.settings) {
      await NativeBridge.openHomeShortcutPermission();
    } else if (action == _ResultAction.widgets) {
      await _apply(asWidget: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final apps = app.installedApps;
    final style = PackStyle.tileStyle(pack);
    final allOn = apps.isNotEmpty && _selected.length == apps.length;

    return Scaffold(
      backgroundColor: GalleryColors.bg,
      appBar: AppBar(
        backgroundColor: GalleryColors.bg,
        foregroundColor: GalleryColors.text,
        title: Text(pack.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (!_loading && apps.isNotEmpty)
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                        if (allOn) {
                          _selected.clear();
                        } else {
                          _selected
                            ..clear()
                            ..addAll(apps.map((e) => e.packageName));
                        }
                      }),
              child: Text(allOn ? 'Clear' : 'All', style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: GalleryColors.accent))
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!, style: const TextStyle(color: GalleryColors.muted)),
                            TextButton(onPressed: _load, child: const Text('Retry')),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 18,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.76,
                        ),
                        itemCount: apps.length,
                        itemBuilder: (context, index) {
                          final item = apps[index];
                          final on = _selected.contains(item.packageName);
                          return _AppTile(
                            label: item.label,
                            selected: on,
                            enabled: !_busy,
                            child: StyledAppIcon(
                              app: item,
                              color: PackStyle.tileColor(pack, index),
                              style: style,
                            ),
                            onTap: () => setState(() {
                              if (on) {
                                _selected.remove(item.packageName);
                              } else {
                                _selected.add(item.packageName);
                              }
                            }),
                          );
                        },
                      ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                children: [
                  if (_busy) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: _total == 0 ? null : _done / _total,
                        minHeight: 6,
                        color: GalleryColors.accent,
                        backgroundColor: const Color(0xFFEDE7FF),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: _busy || _loading ? null : () => _apply(asWidget: false),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1C1C22),
                        disabledBackgroundColor: const Color(0xFF1C1C22).withValues(alpha: 0.35),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      child: Text(
                        _busy
                            ? 'Applying $_done of $_total…'
                            : _selected.isEmpty
                                ? 'Select apps'
                                : 'Apply ${_selected.length} to Home',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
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

class _AppTile extends StatelessWidget {
  const _AppTile({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.child,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: selected ? 1 : 0.55,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    child,
                    Positioned(
                      right: -2,
                      top: -2,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 160),
                        scale: selected ? 1 : 0,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: GalleryColors.accent,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? GalleryColors.text : GalleryColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _ResultAction { done, settings, widgets }

class _ResultSheet extends StatelessWidget {
  const _ResultSheet({
    required this.applied,
    required this.total,
    required this.xiaomi,
    required this.showWidgets,
  });

  final int applied;
  final int total;
  final bool xiaomi;
  final bool showWidgets;

  @override
  Widget build(BuildContext context) {
    final ok = applied > 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 12 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: ok ? GalleryColors.accentSoft : const Color(0xFFFFF1F2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              ok ? Icons.check_rounded : Icons.home_outlined,
              color: ok ? GalleryColors.accent : const Color(0xFFE5484D),
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ok ? 'Applied' : 'Allow Home shortcuts',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.3),
          ),
          const SizedBox(height: 6),
          Text(
            ok
                ? '$applied of $total icons sent to Home'
                : xiaomi
                    ? 'Allow Home screen shortcuts, then try again.'
                    : 'Nothing was added. Try again.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: GalleryColors.muted, fontWeight: FontWeight.w600, height: 1.35),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, _ResultAction.done),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1C1C22),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
          if (!ok && xiaomi)
            TextButton(
              onPressed: () => Navigator.pop(context, _ResultAction.settings),
              child: const Text('Open settings'),
            ),
          if (showWidgets)
            TextButton(
              onPressed: () => Navigator.pop(context, _ResultAction.widgets),
              child: const Text('Add as widgets'),
            ),
          if (ok || (!xiaomi && !showWidgets)) const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ApplySheet extends StatelessWidget {
  const _ApplySheet({
    required this.xiaomi,
    required this.asWidget,
    required this.count,
    required this.onOpenSettings,
  });

  final bool xiaomi;
  final bool asWidget;
  final int count;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 16 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Apply $count icons',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            xiaomi || asWidget ? 'Tap Add on each prompt.' : 'Confirm Add if Android asks.',
            style: const TextStyle(color: GalleryColors.muted, fontWeight: FontWeight.w600),
          ),
          if (xiaomi && !asWidget) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onOpenSettings, child: const Text('Shortcut settings')),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1C1C22),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Apply now', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
