import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/wallpapers.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../ui/glass.dart';
import '../ui/glass_icons.dart';
import '../ui/motion.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'splash_screen.dart';
import 'wallpapers_screen.dart';
import 'widgets_screen.dart';

class LustreApp extends StatelessWidget {
  const LustreApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'Glass Widgets',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.dark,
            home: const SplashScreen(next: AppShell()),
          );
        },
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  final _pages = const [
    HomeScreen(),
    WidgetsScreen(),
    WallpapersScreen(),
    FavoritesScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreAfterWallpaper());
  }

  void _restoreAfterWallpaper() {
    if (!mounted) return;
    final id = AppScope.of(context).storage.consumeWallpaperResume();
    if (id == null) return;

    WallpaperItem? item;
    for (final w in WallpaperCatalog.items) {
      if (w.id == id) {
        item = w;
        break;
      }
    }

    setState(() => _index = 2);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || item == null) return;
      Navigator.of(context).push(
        SoftPageRoute(builder: (_) => WallpaperPreviewScreen(item: item!, restoredAfterSet: true)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MeshBackdrop(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,
        drawer: const _AppDrawer(),
        body: SafeArea(
          child: Column(
            children: [
              if (_index != 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: softTabTransition,
                      child: Text(
                        switch (_index) {
                          1 => 'Widgets',
                          2 => 'Wallpapers',
                          3 => 'Favorites',
                          _ => 'Settings',
                        },
                        key: ValueKey(_index),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: IndexedStack(
                  index: _index,
                  sizing: StackFit.expand,
                  children: _pages,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    color: Colors.white.withValues(alpha: 0.08),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    child: Row(
                      children: [
                        _NavItem(glyph: GlassGlyph.home, label: 'Home', selected: _index == 0, onTap: () => _select(0)),
                        _NavItem(glyph: GlassGlyph.widgets, label: 'Widgets', selected: _index == 1, onTap: () => _select(1)),
                        _NavItem(glyph: GlassGlyph.wallpaper, label: 'Wallpapers', selected: _index == 2, onTap: () => _select(2)),
                        _NavItem(glyph: GlassGlyph.heart, label: 'Favorites', selected: _index == 3, onTap: () => _select(3)),
                        _NavItem(glyph: GlassGlyph.settings, label: 'Settings', selected: _index == 4, onTap: () => _select(4)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _select(int value) {
    HapticFeedback.selectionClick();
    setState(() => _index = value);
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.glyph,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final GlassGlyph glyph;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF5EEAD4) : Colors.white54;
    final shown = selected && glyph == GlassGlyph.heart ? GlassGlyph.heartFilled : glyph;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: GlassIcon(shown, size: 20, color: color, stroke: selected ? 1.9 : 1.6),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0C1218),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          children: [
            const Text(
              'Glass Widgets',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Offline home screen glass',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.search_rounded, color: Colors.white70),
              title: const Text('Search', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.widgets_rounded, color: Colors.white70),
              title: const Text('All widgets', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WidgetsScreen(standalone: true)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
