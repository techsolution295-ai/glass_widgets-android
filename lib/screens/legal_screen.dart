import 'dart:ui';

import 'package:flutter/material.dart';

import '../ui/glass.dart';

enum LegalKind { privacy, terms, support }

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.kind});

  final LegalKind kind;

  @override
  Widget build(BuildContext context) {
    final title = switch (kind) {
      LegalKind.privacy => 'Privacy Policy',
      LegalKind.terms => 'Terms & Conditions',
      LegalKind.support => 'Support',
    };
    final body = switch (kind) {
      LegalKind.privacy => _privacy,
      LegalKind.terms => _terms,
      LegalKind.support => _support,
    };

    return MeshBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 18, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                    Expanded(
                      child: Text(
                        title,
                        softWrap: true,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.white.withValues(alpha: 0.07),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                          ),
                          child: Text(
                            body,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 14,
                              height: 1.55,
                            ),
                          ),
                        ),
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
