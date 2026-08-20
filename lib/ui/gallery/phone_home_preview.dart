import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../models/content_models.dart';
import '../../models/models.dart';
import '../../state/app_controller.dart';
import 'pack_style.dart';
import 'geometric_icons.dart';
import 'network_thumb.dart';
import 'styled_app_icon.dart';

/// Screenshot-style phone home screen: wallpaper + widget + icon grid + dock.
class PhoneHomePreview extends StatelessWidget {
  const PhoneHomePreview({
    super.key,
    required this.item,
    this.showLive = true,
  });

  final ContentItem item;
  final bool showLive;

  @override
  Widget build(BuildContext context) {
    final seed = item.id.hashCode;
    final apps = AppScope.maybeOf(context)?.installedApps ?? const <InstalledApp>[];
    final style = PackStyle.tileStyle(item);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkThumb(url: item.gridImage, memCacheWidth: 640),
          const ColoredBox(color: Color(0x14000000)),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Column(
              children: [
                const _StatusBar(),
                const SizedBox(height: 6),
                _HeroWidget(item: item, seed: seed),
                const SizedBox(height: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: _IconGrid(item: item, apps: apps, style: style),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(height: 42, child: _Dock(item: item, apps: apps, style: style)),
                const SizedBox(height: 6),
                Center(
                  child: Container(
                    width: 28,
                    height: 3,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showLive && item.live)
            const Positioned(left: 8, top: 8, child: _LiveBadge()),
        ],
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: const Color(0xFF3D8BFF), borderRadius: BorderRadius.circular(8)),
      child: const Text('Live', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('H:mm').format(DateTime.now());
    return Row(
      children: [
        Text(time, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
        const Spacer(),
        Icon(Icons.signal_cellular_alt_rounded, size: 10, color: Colors.white.withValues(alpha: 0.9)),
        const SizedBox(width: 3),
        Icon(Icons.wifi_rounded, size: 10, color: Colors.white.withValues(alpha: 0.9)),
        const SizedBox(width: 3),
        Icon(Icons.battery_full_rounded, size: 10, color: Colors.white.withValues(alpha: 0.9)),
      ],
    );
  }
}

class _HeroWidget extends StatelessWidget {
  const _HeroWidget({required this.item, required this.seed});

  final ContentItem item;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final style = seed % 3;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: style == 2 ? 0.16 : 0.88),
        borderRadius: BorderRadius.circular(14),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: style == 0
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE').format(now),
                    style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Color(0xFF7B5CFF)),
                  ),
                  Text(
                    DateFormat('d MMM').format(now),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1C1C22), height: 1.1),
                  ),
                ],
              )
            : style == 1
                ? Row(
                    children: [
                      const Icon(Icons.wb_sunny_rounded, color: Color(0xFFFFB020), size: 18),
                      const SizedBox(width: 6),
                      Text(
                        '${22 + (seed % 8)}°  ${item.category}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1C1C22)),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Text(
                        DateFormat('HH:mm').format(now),
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w200, letterSpacing: 1),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.schedule_rounded, color: Colors.white70, size: 14),
                    ],
                  ),
      ),
    );
  }
}

class _IconGrid extends StatelessWidget {
  const _IconGrid({required this.item, required this.apps, required this.style});

  final ContentItem item;
  final List<InstalledApp> apps;
  final IconTileStyle style;

  static const _glyphs = [
    'phone', 'camera', 'music', 'mail',
    'calendar', 'cloud', 'gear', 'heart',
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = 6.0;
        final cell = ((constraints.maxWidth - gap * 3) / 4).clamp(12.0, 48.0);
        Widget iconAt(int i) {
          return SizedBox(
            width: cell,
            height: cell,
            child: StyledAppIcon(
              app: i < apps.length ? apps[i] : null,
              color: PackStyle.tileColor(item, i),
              style: style,
              fallbackGlyph: _glyphs[i % _glyphs.length],
            ),
          );
        }

        Widget row(int start) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (var i = start; i < start + 4; i++) iconAt(i)],
          );
        }

        final twoRows = constraints.maxHeight >= cell * 2 + gap + 4;
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: constraints.maxWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                row(0),
                if (twoRows) ...[
                  SizedBox(height: gap),
                  row(4),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Dock extends StatelessWidget {
  const _Dock({required this.item, required this.apps, required this.style});

  final ContentItem item;
  final List<InstalledApp> apps;
  final IconTileStyle style;

  @override
  Widget build(BuildContext context) {
    const glyphs = ['phone', 'camera', 'music', 'mail'];
    final dock = apps.length > 8 ? apps.sublist(8) : apps;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: StyledAppIcon(
                  app: i < dock.length ? dock[i] : null,
                  color: PackStyle.tileColor(item, 8 + i),
                  style: style,
                  fallbackGlyph: glyphs[i],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
