import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../../ui/gallery/app_header.dart';
import '../../ui/gallery/gallery_theme.dart';
import '../../ui/motion.dart';
import '../legal_screen.dart';

class SettingsGalleryScreen extends StatelessWidget {
  const SettingsGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        const SliverToBoxAdapter(
          child: GalleryPageHeader(
            eyebrow: 'App',
            title: 'Settings',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverList.list(
            children: [
              const _HeroCard(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.star_rounded,
                      iconColor: const Color(0xFFE8A020),
                      wash: const Color(0xFFFFF4DC),
                      title: 'Rate',
                      subtitle: 'On Play',
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: GalleryColors.text,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            content: const Text('Play Store link comes after publishing.'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.ios_share_rounded,
                      iconColor: GalleryColors.accent,
                      wash: GalleryColors.accentSoft,
                      title: 'Share',
                      subtitle: 'A friend',
                      onTap: () {
                        HapticFeedback.selectionClick();
                        SharePlus.instance.share(
                          ShareParams(
                            text: 'Glass Widgets — free offline home screen glass. No ads, no accounts.',
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              const _SectionLabel('Legal'),
              const SizedBox(height: 10),
              _Group(
                children: [
                  _LegalRow(
                    icon: Icons.shield_outlined,
                    title: 'Privacy',
                    subtitle: 'Everything stays on this phone',
                    onTap: () => _openLegal(context, LegalKind.privacy),
                  ),
                  const _Hairline(),
                  _LegalRow(
                    icon: Icons.description_outlined,
                    title: 'Terms',
                    subtitle: 'How the app is meant to be used',
                    onTap: () => _openLegal(context, LegalKind.terms),
                  ),
                  const _Hairline(),
                  _LegalRow(
                    icon: Icons.mail_outline_rounded,
                    title: 'Support',
                    subtitle: 'Help, tips, and contact',
                    onTap: () => _openLegal(context, LegalKind.support),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static void _openLegal(BuildContext context, LegalKind kind) {
    HapticFeedback.selectionClick();
    Navigator.push(context, SoftPageRoute(builder: (_) => LegalScreen(kind: kind)));
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B6CFF), Color(0xFF5B3FE8)],
        ),
        boxShadow: const [BoxShadow(color: Color(0x337B5CFF), blurRadius: 20, offset: Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lustre',
                      style: GoogleFonts.cormorantGaramond(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                        height: 1.05,
                      ),
                    ),
                    Text(
                      'Glass widgets',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Widgets, papers, and icons — kept on your phone. No account. No paywall.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.82), height: 1.45, fontSize: 14),
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill('Offline'),
              _Pill('No ads'),
              _Pill('On device'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.2),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.iconColor,
    required this.wash,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color wash;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: wash, borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(height: 14),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.2)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: GalleryColors.muted, fontWeight: FontWeight.w600, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Column(children: children),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, indent: 70, endIndent: 16, color: Color(0xFFF0F0F4));
  }
}

class _LegalRow extends StatelessWidget {
  const _LegalRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: GalleryColors.accentSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: GalleryColors.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(color: GalleryColors.muted, fontSize: 12, height: 1.3)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: GalleryColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
