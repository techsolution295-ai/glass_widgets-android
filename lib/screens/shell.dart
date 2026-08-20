import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../ui/gallery/gallery_theme.dart';
import '../ui/motion.dart';
import 'content_detail_screen.dart';
import 'gallery/icons_gallery_screen.dart';
import 'gallery/my_gallery_screen.dart';
import 'gallery/settings_gallery_screen.dart';
import 'gallery/themes_gallery_screen.dart';
import 'gallery/widgets_gallery_screen.dart';
import 'splash_screen.dart';
import 'wallpapers_screen.dart';
import '../data/wallpapers.dart';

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
            themeMode: ThemeMode.light,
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

  static const _pages = [
    ThemesGalleryScreen(),
    WidgetsGalleryScreen(),
    IconsGalleryScreen(),
    MyGalleryScreen(),
    SettingsGalleryScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreAfterWallpaper());
  }

  void _restoreAfterWallpaper() {
    if (!mounted) return;
    final app = AppScope.of(context);
    final id = app.storage.consumeWallpaperResume();
    if (id == null) return;
    final paper = WallpaperCatalog.byId(id);
    final item = app.catalog.byId(id);
    if (paper == null && item == null) return;
    setState(() => _index = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (paper != null && paper.hasAsset) {
        Navigator.of(context).push(
          SoftPageRoute(builder: (_) => WallpaperPreviewScreen(item: paper)),
        );
        return;
      }
      if (item == null) return;
      Navigator.of(context).push(
        SoftPageRoute(builder: (_) => ContentDetailScreen(item: item)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: GalleryColors.bg,
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          sizing: StackFit.expand,
          children: _pages,
        ),
      ),
      bottomNavigationBar: _GalleryNav(
        index: _index,
        onSelect: (value) {
          HapticFeedback.selectionClick();
          setState(() => _index = value);
        },
      ),
    );
  }
}

class _GalleryNav extends StatelessWidget {
  const _GalleryNav({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              _Item(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'Home',
                selected: index == 0,
                onTap: () => onSelect(0),
              ),
              _Item(
                icon: Icons.widgets_outlined,
                selectedIcon: Icons.widgets_rounded,
                label: 'Widgets',
                selected: index == 1,
                onTap: () => onSelect(1),
              ),
              _Item(
                icon: Icons.apps_outlined,
                selectedIcon: Icons.apps_rounded,
                label: 'Icons',
                selected: index == 2,
                onTap: () => onSelect(2),
              ),
              _Item(
                icon: Icons.bookmark_border_rounded,
                selectedIcon: Icons.bookmark_rounded,
                label: 'My',
                selected: index == 3,
                onTap: () => onSelect(3),
              ),
              _Item(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings_rounded,
                label: 'Settings',
                selected: index == 4,
                onTap: () => onSelect(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? GalleryColors.accent : const Color(0xFF9A9AA3);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 42,
                height: 32,
                decoration: BoxDecoration(
                  color: selected ? GalleryColors.accentSoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(selected ? selectedIcon : icon, color: color, size: 22),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
