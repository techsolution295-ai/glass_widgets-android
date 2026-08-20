import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../screens/search_screen.dart';
import '../../ui/motion.dart';
import 'gallery_theme.dart';

class GalleryPageHeader extends StatelessWidget {
  const GalleryPageHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 14, 12, 10),
  });

  final String eyebrow;
  final String title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  static const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  static String weekday([DateTime? now]) => days[(now ?? DateTime.now()).weekday - 1];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    eyebrow,
                    style: GoogleFonts.dmSans(
                      color: GalleryColors.muted,
                      fontWeight: FontWeight.w400,
                      fontSize: 13,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 34,
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                      color: GalleryColors.text,
                      letterSpacing: -0.2,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class HomeGreetingHeader extends StatefulWidget {
  const HomeGreetingHeader({super.key});

  @override
  State<HomeGreetingHeader> createState() => _HomeGreetingHeaderState();
}

class _HomeGreetingHeaderState extends State<HomeGreetingHeader> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _greeting {
    final hour = _now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    if (hour < 21) return 'Good evening';
    return 'Good night';
  }

  @override
  Widget build(BuildContext context) {
    return GalleryPageHeader(eyebrow: GalleryPageHeader.weekday(_now), title: _greeting);
  }
}

class IconsGreetingHeader extends StatefulWidget {
  const IconsGreetingHeader({super.key});

  @override
  State<IconsGreetingHeader> createState() => _IconsGreetingHeaderState();
}

class _IconsGreetingHeaderState extends State<IconsGreetingHeader> {
  DateTime _now = DateTime.now();

  String get _title {
    final hour = _now.hour;
    if (hour < 12) return 'A fresh grid';
    if (hour < 17) return 'Quiet icons';
    if (hour < 21) return 'Softer tiles';
    return 'Night icons';
  }

  @override
  Widget build(BuildContext context) {
    _now = DateTime.now();
    return GalleryPageHeader(eyebrow: GalleryPageHeader.weekday(_now), title: _title);
  }
}

class SearchEntryButton extends StatelessWidget {
  const SearchEntryButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.push(context, SoftPageRoute(builder: (_) => const SearchScreen())),
      icon: const Icon(Icons.search_rounded),
    );
  }
}
