import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../ui/gallery/gallery_theme.dart';

enum LegalKind { privacy, terms, support }

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.kind});

  final LegalKind kind;

  @override
  Widget build(BuildContext context) {
    final title = switch (kind) {
      LegalKind.privacy => 'Privacy',
      LegalKind.terms => 'Terms',
      LegalKind.support => 'Support',
    };
    final body = switch (kind) {
      LegalKind.privacy => _privacy,
      LegalKind.terms => _terms,
      LegalKind.support => _support,
    };

    return Scaffold(
      backgroundColor: GalleryColors.bg,
      appBar: AppBar(
        backgroundColor: GalleryColors.bg,
        foregroundColor: GalleryColors.text,
        title: Text(
          title,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 28,
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.italic,
            color: GalleryColors.text,
          ),
        ),
      ),
      body: ListView(
        physics: GalleryScroll.physics,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 12, offset: Offset(0, 4))],
            ),
            child: Text(
              body,
              style: const TextStyle(
                color: GalleryColors.text,
                fontSize: 14.5,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _privacy = '''
Glass Widgets is built to work entirely on your device.

We do not run a backend, we do not use Firebase, and we do not create accounts or collect analytics.

Data that stays on your phone
• Favorite widgets
• Widget appearance settings
• Selected photos for photo widgets
• Chosen app shortcuts
• Theme and style preferences

Photos are read only when you pick them. Calendar access is requested only if you add the upcoming-events widget. Compass uses device sensors. Music controls use Android media keys. Wallpapers are drawn or stored on-device.

This app does not need the internet for clocks, battery, calendar, photos, quotes, compass, wallpapers, shortcuts, favorites, or settings.

If you uninstall the app, local preferences stored by Glass Widgets are removed by Android.
''';

const _terms = '''
Glass Widgets is provided free of charge, as-is, for personal use on your Android device.

You may customize widgets, add them to your home screen, and use the built-in wallpapers. Do not redistribute the app as your own product.

Home screen widgets depend on your launcher. Some launchers do not support pinning widgets from inside an app; in that case, add widgets from the system widget picker.

Glass Widgets is not affiliated with Google. In-app previews are a close representation of home screen tiles; exact blur and transparency can vary by launcher and Android version.

By using Glass Widgets you agree that core features are intended to work offline and that no subscription or account is required for this version.
''';

const _support = '''
Need help with Glass Widgets?

Common tips
• Home screen widgets: long-press your home screen and open the widget picker, then choose Glass Widgets / Lustre.
• If “Add widget” does not pin a tile, your launcher may not support in-app pinning — use the system picker instead.
• Photo widgets: pick an image from your gallery inside the widget detail screen.
• Compass / battery / calendar: permissions or sensors are requested only when that widget needs them.
• Favorites and styles are saved on this device only.

Contact
For questions, feedback, or bug reports, email:
support@glasswidgets.app

Please include your Android version and a short description of the issue. We aim to reply when we can — the app itself stays offline and free.

Uninstall note
When you uninstall Glass Widgets, Android removes the app, home-screen widgets from this app, and local settings/favorites stored by the app.

System wallpaper set with “Set wallpaper” and images saved to your gallery stay on the phone — Android does not let apps undo those after uninstall. Change wallpaper anytime in your phone Settings → Wallpaper.
''';
