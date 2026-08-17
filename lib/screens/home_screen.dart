import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../ui/glass_icons.dart';
import '../ui/motion.dart';
import 'widget_detail_screen.dart';
import 'widgets_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PageController _featuredCtrl = PageController(viewportFraction: 0.88);
  final ValueNotifier<int> _featuredIndex = ValueNotifier(0);

  static final _featured = [
    WidgetCatalog.byId('clock_premium'),
    WidgetCatalog.byId('battery_circular'),
    WidgetCatalog.byId('calendar_date'),
  ];

  static final _popular = [
    WidgetCatalog.byId('photo_glass'),
    WidgetCatalog.byId('quote_motivation'),
    WidgetCatalog.byId('music_glass'),
    WidgetCatalog.byId('compass_glass'),
  ];

  static final _newest = [
    WidgetCatalog.byId('clock_digital'),
    WidgetCatalog.byId('battery_status'),
    WidgetCatalog.byId('shortcut_quick'),
    WidgetCatalog.byId('calendar_month'),
  ];

  static const _categories = <(WidgetCategory?, String, IconData, Color)>[
    (WidgetCategory.clock, 'Clock', CupertinoIcons.clock_fill, Color(0xFF5EEAD4)),
    (WidgetCategory.battery, 'Battery', CupertinoIcons.battery_100, Color(0xFF86EFAC)),
    (WidgetCategory.calendar, 'Calendar', CupertinoIcons.calendar, Color(0xFF93C5FD)),
    (WidgetCategory.photo, 'Photo', CupertinoIcons.photo_fill, Color(0xFFC4B5FD)),
    (WidgetCategory.quotes, 'Quotes', CupertinoIcons.quote_bubble_fill, Color(0xFFFCD34D)),
    (null, 'More', CupertinoIcons.square_grid_2x2_fill, Color(0xFF67E8F9)),
  ];

  @override
  void dispose() {
    _featuredCtrl.dispose();
    _featuredIndex.dispose();
    super.dispose();
  }

  void _openWidgets([WidgetCategory? category]) {
    Navigator.push(
      context,
      SoftPageRoute(builder: (_) => WidgetsScreen(initialCategory: category, standalone: true)),
    );
  }

  void _openDetail(WidgetItem item) {
    Navigator.push(context, SoftPageRoute(builder: (_) => WidgetDetailScreen(item: item)));
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return FadeRise(
      duration: const Duration(milliseconds: 380),
      offset: 10,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TopBar(greeting: _greeting),
            const SizedBox(height: 12),
            SizedBox(
              height: 82,
              child: _CategoryStrip(categories: _categories, onTap: _openWidgets),
            ),
            const SizedBox(height: 10),
            _SectionLabel(title: 'Featured', glyph: GlassGlyph.spark, onViewAll: () => _openWidgets()),
            const SizedBox(height: 8),
            Expanded(
              flex: 50,
              child: PageView.builder(
                controller: _featuredCtrl,
                itemCount: _featured.length,
                padEnds: false,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (i) => _featuredIndex.value = i,
                itemBuilder: (context, index) {
                  final item = _featured[index];
                  return Padding(
                    padding: EdgeInsets.only(right: index == _featured.length - 1 ? 0 : 12),
                    child: _FeaturedShowcase(
                      item: item,
                      style: index,
                      onTap: () => _openDetail(item),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<int>(
              valueListenable: _featuredIndex,
              builder: (context, index, _) => _PageDots(count: _featured.length, index: index),
            ),
            const SizedBox(height: 8),
            _SectionLabel(title: 'Popular', glyph: GlassGlyph.fire, onViewAll: () => _openWidgets()),
            const SizedBox(height: 8),
            Expanded(
              flex: 24,
              child: _CardRow(items: _popular, styleBase: 0, onTap: _openDetail),
            ),
            const SizedBox(height: 8),
            _SectionLabel(title: 'New', glyph: GlassGlyph.spark, onViewAll: () => _openWidgets()),
            const SizedBox(height: 8),
            Expanded(
              flex: 24,
              child: _CardRow(items: _newest, styleBase: 10, onTap: _openDetail),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Glass Widgets',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Crafted for a calmer home screen',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.42),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({required this.categories, required this.onTap});

  final List<(WidgetCategory?, String, IconData, Color)> categories;
  final void Function(WidgetCategory?) onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final (category, label, icon, color) = categories[index];
        return GestureDetector(
          onTap: () => onTap(category),
          child: SizedBox(
            width: 70,
            child: Column(
              children: [
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white.withValues(alpha: 0.08),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    child: Center(
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              color.withValues(alpha: 0.32),
                              color.withValues(alpha: 0.08),
                            ],
                          ),
                          border: Border.all(color: color.withValues(alpha: 0.4)),
                          boxShadow: [
                            BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 12),
                          ],
                        ),
                        child: Icon(icon, color: color, size: 22),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, required this.glyph, required this.onViewAll});

  final String title;
  final GlassGlyph glyph;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GlassIcon(glyph, size: 16, color: const Color(0xFF5EEAD4)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onViewAll,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'See all',
                style: TextStyle(color: Color(0xFF5EEAD4), fontSize: 12, fontWeight: FontWeight.w600),
              ),
              SizedBox(width: 2),
              GlassIcon(GlassGlyph.chevron, size: 12, color: Color(0xFF5EEAD4)),
            ],
          ),
        ),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final on = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: on ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: on ? const Color(0xFF5EEAD4) : Colors.white24,
            borderRadius: BorderRadius.circular(99),
          ),
        );
      }),
    );
  }
}

class _Heart extends StatelessWidget {
  const _Heart({required this.id, this.bare = false});

  final String id;
  final bool bare;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final liked = app.isFavorite(id);
    final icon = GlassIcon(
      liked ? GlassGlyph.heartFilled : GlassGlyph.heart,
      size: bare ? 16 : 15,
      color: liked ? const Color(0xFFFF7A9A) : Colors.white70,
    );

    return GestureDetector(
      onTap: () => app.toggleFavorite(id),
      behavior: HitTestBehavior.opaque,
      child: bare
          ? Padding(
              padding: const EdgeInsets.all(4),
              child: icon,
            )
          : Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.3),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Center(child: icon),
            ),
    );
  }
}

class _FeaturedShowcase extends StatelessWidget {
  const _FeaturedShowcase({required this.item, required this.style, required this.onTap});

  final WidgetItem item;
  final int style;
  final VoidCallback onTap;

  Color get _accent => switch (style) {
        0 => const Color(0xFF5EEAD4),
        1 => const Color(0xFF86EFAC),
        _ => const Color(0xFF93C5FD),
      };

  GlassGlyph get _glyph => switch (style) {
        0 => GlassGlyph.clock,
        1 => GlassGlyph.battery,
        _ => GlassGlyph.calendar,
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: switch (style) {
                    0 => const [Color(0xFF0B1A20), Color(0xFF134048), Color(0xFF0A2430)],
                    1 => const [Color(0xFF0E1C14), Color(0xFF1A3D28), Color(0xFF0C2418)],
                    _ => const [Color(0xFF121826), Color(0xFF243554), Color(0xFF101828)],
                  },
                ),
              ),
            ),
            Positioned(
              right: -40,
              top: -30,
              child: IgnorePointer(
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _accent.withValues(alpha: 0.32),
                        _accent.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: -20,
              bottom: -30,
              child: IgnorePointer(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.08),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 70,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white.withValues(alpha: 0.12), Colors.white.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GlassIconBadge(glyph: _glyph, color: _accent, size: 34, iconSize: 16),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.category.label.toUpperCase(),
                              style: TextStyle(
                                color: _accent.withValues(alpha: 0.9),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.3,
                              ),
                            ),
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      _Heart(id: item.id),
                    ],
                  ),
                  Expanded(child: Center(child: _FeaturedPreview(style: style, accent: _accent))),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.sizes.join('  ·  '),
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 11),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: _accent.withValues(alpha: 0.18),
                          border: Border.all(color: _accent.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Preview', style: TextStyle(color: _accent, fontSize: 11, fontWeight: FontWeight.w700)),
                            const SizedBox(width: 4),
                            GlassIcon(GlassGlyph.chevron, size: 11, color: _accent),
                          ],
                        ),
                      ),
                    ],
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

class _FeaturedPreview extends StatelessWidget {
  const _FeaturedPreview({required this.style, required this.accent});

  final int style;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, _) {
        final now = DateTime.now();
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: switch (style) {
            0 => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 108,
                    height: 108,
                    child: CustomPaint(painter: _PremiumClockPainter(now, accent)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('HH:mm').format(now),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w200,
                      letterSpacing: 2,
                      height: 1,
                    ),
                  ),
                  Text(
                    DateFormat('EEEE · MMM d').format(now),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12, letterSpacing: 0.4),
                  ),
                ],
              ),
            1 => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 108,
                    height: 108,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 108,
                          height: 108,
                          child: CircularProgressIndicator(
                            value: 0.78,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            backgroundColor: Colors.white.withValues(alpha: 0.1),
                            color: accent,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GlassIcon(GlassGlyph.bolt, size: 18, color: accent),
                            const SizedBox(height: 2),
                            const Text(
                              '78%',
                              style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600, height: 1),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Charging now', style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12)),
                ],
              ),
            _ => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('EEEE').format(now).toUpperCase(),
                    style: TextStyle(
                      color: accent.withValues(alpha: 0.95),
                      fontSize: 12,
                      letterSpacing: 2.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${now.day}',
                    style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.w200, height: 1),
                  ),
                  Text(
                    DateFormat('MMMM y').format(now),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                  ),
                ],
              ),
          },
        );
      },
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.items, required this.styleBase, required this.onTap});

  final List<WidgetItem> items;
  final int styleBase;
  final void Function(WidgetItem) onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        final meta = _miniMeta(styleBase + index);
        return AspectRatio(
          aspectRatio: 0.88,
          child: _MiniCard(
            item: item,
            title: meta.$1,
            subtitle: meta.$2,
            glyph: meta.$3,
            accent: meta.$4,
            onTap: () => onTap(item),
          ),
        );
      },
    );
  }

  (String, String, GlassGlyph, Color) _miniMeta(int style) => switch (style) {
        0 => ('Photo', 'Soft frame', GlassGlyph.photo, const Color(0xFFC4B5FD)),
        1 => ('Quotes', 'Daily line', GlassGlyph.quotes, const Color(0xFFFCD34D)),
        2 => ('Music', 'Now playing', GlassGlyph.music, const Color(0xFF5EEAD4)),
        3 => ('Compass', 'True north', GlassGlyph.compass, const Color(0xFF67E8F9)),
        10 => ('Digital', 'Clean time', GlassGlyph.clock, const Color(0xFF5EEAD4)),
        11 => ('Battery', 'Live level', GlassGlyph.battery, const Color(0xFF86EFAC)),
        12 => ('Launch', 'Quick open', GlassGlyph.launch, const Color(0xFF93C5FD)),
        13 => ('Calendar', 'Today', GlassGlyph.calendar, const Color(0xFF93C5FD)),
        _ => ('Widget', 'Glass', GlassGlyph.spark, const Color(0xFF5EEAD4)),
      };
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.item,
    required this.title,
    required this.subtitle,
    required this.glyph,
    required this.accent,
    required this.onTap,
  });

  final WidgetItem item;
  final String title;
  final String subtitle;
  final GlassGlyph glyph;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.16),
              Colors.white.withValues(alpha: 0.06),
            ],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              Positioned(
                top: 2,
                right: 2,
                child: _Heart(id: item.id, bare: true),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: GlassIconBadge(
                          glyph: glyph,
                          color: accent,
                          size: 46,
                          iconSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.45),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.15,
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

class _PremiumClockPainter extends CustomPainter {
  _PremiumClockPainter(this.time, this.accent);

  final DateTime time;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = accent.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      c,
      r - 8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.08),
    );

    for (var i = 0; i < 60; i++) {
      final a = i * math.pi / 30 - math.pi / 2;
      final d = Offset(math.cos(a), math.sin(a));
      final major = i % 5 == 0;
      canvas.drawLine(
        c + d * (r - (major ? 10 : 5)),
        c + d * r,
        Paint()
          ..color = major ? accent.withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.2)
          ..strokeWidth = major ? 1.6 : 0.8
          ..strokeCap = StrokeCap.round,
      );
    }

    void hand(double f, double len, double w, Color color) {
      final a = f * 2 * math.pi - math.pi / 2;
      canvas.drawLine(
        c,
        c + Offset(math.cos(a), math.sin(a)) * len,
        Paint()
          ..color = color
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round,
      );
    }

    hand((time.hour % 12 + time.minute / 60) / 12, r * 0.48, 3, Colors.white);
    hand((time.minute + time.second / 60) / 60, r * 0.7, 2, Colors.white.withValues(alpha: 0.9));
    hand(time.second / 60, r * 0.78, 1.2, accent);
    canvas.drawCircle(c, 3.2, Paint()..color = accent);
    canvas.drawCircle(c, 1.4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _PremiumClockPainter oldDelegate) => oldDelegate.time != time;
}
