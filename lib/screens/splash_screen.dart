import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../ui/gallery/gallery_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.next});

  final Widget next;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _pulse;
  late final AnimationController _bar;

  late final Animation<double> _fade;
  late final Animation<double> _rise;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: GalleryColors.bg,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat(reverse: true);
    _bar = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

    _fade = CurvedAnimation(parent: _intro, curve: const Interval(0, 0.45, curve: Curves.easeOut));
    _rise = Tween<double>(begin: 18, end: 0).animate(
      CurvedAnimation(parent: _intro, curve: const Interval(0, 0.5, curve: Curves.easeOutCubic)),
    );
    _scale = Tween<double>(begin: 0.92, end: 1).animate(
      CurvedAnimation(parent: _intro, curve: const Interval(0, 0.55, curve: Curves.easeOutCubic)),
    );

    _intro.forward();
    _intro.addStatusListener((status) {
      if (status != AnimationStatus.completed || !mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => widget.next,
          transitionDuration: const Duration(milliseconds: 480),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(
              opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
              child: child,
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    _bar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: GalleryColors.bg,
      body: AnimatedBuilder(
        animation: Listenable.merge([_intro, _pulse, _bar]),
        builder: (context, _) {
          final glow = 0.55 + (_pulse.value * 0.45);
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -size.height * 0.08,
                right: -80,
                child: _Orb(color: GalleryColors.accent, size: 280, opacity: 0.14 * glow),
              ),
              Positioned(
                bottom: size.height * 0.12,
                left: -90,
                child: _Orb(color: const Color(0xFFB8A4FF), size: 240, opacity: 0.16 * glow),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 5),
                    FadeTransition(
                      opacity: _fade,
                      child: Transform.translate(
                        offset: Offset(0, _rise.value),
                        child: Transform.scale(
                          scale: _scale.value,
                          child: Column(
                            children: [
                              Container(
                                width: 86,
                                height: 86,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(26),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFF8B6CFF), Color(0xFF5B3FE8)],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: GalleryColors.accent.withValues(alpha: 0.28 * glow),
                                      blurRadius: 28,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 38),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                'Lustre',
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w500,
                                  fontStyle: FontStyle.italic,
                                  color: GalleryColors.text,
                                  height: 1.05,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Glass widgets',
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: GalleryColors.muted,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 4),
                    FadeTransition(
                      opacity: _fade,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 36 + MediaQuery.paddingOf(context).bottom),
                        child: _AccentBar(progress: _bar.value),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.color, required this.size, required this.opacity});

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentBar extends StatelessWidget {
  const _AccentBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    const width = 96.0;
    final travel = (progress * (width + 36)) - 18;
    return SizedBox(
      width: width,
      height: 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: Stack(
          children: [
            const ColoredBox(color: GalleryColors.accentSoft),
            Positioned(
              left: travel,
              top: 0,
              bottom: 0,
              child: Container(
                width: 36,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0x007B5CFF),
                      GalleryColors.accent,
                      Color(0x007B5CFF),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
