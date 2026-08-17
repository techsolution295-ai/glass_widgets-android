import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.next});

  final Widget next;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _glow;
  late final AnimationController _shimmer;

  late final Animation<double> _heroFade;
  late final Animation<double> _heroScale;
  late final Animation<double> _heroRise;
  late final Animation<double> _loaderFade;

  static const _heroAsset = 'assets/branding/splash_hero.png';

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF10151E),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _glow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _heroFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );
    _heroScale = Tween<double>(begin: 0.88, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );
    _heroRise = Tween<double>(begin: 28, end: 0).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
      ),
    );
    _loaderFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.4, 0.65, curve: Curves.easeOut),
    );

    _intro.forward();
    _intro.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => widget.next,
            transitionDuration: const Duration(milliseconds: 520),
            transitionsBuilder: (_, animation, _, child) {
              return FadeTransition(
                opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
                child: child,
              );
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _glow.dispose();
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final heroWidth = (size.width * 0.52).clamp(168.0, 220.0);

    return Scaffold(
      backgroundColor: const Color(0xFF12161E),
      body: AnimatedBuilder(
        animation: Listenable.merge([_intro, _glow, _shimmer]),
        builder: (context, _) {
          final glow = 0.55 + (_glow.value * 0.45);
          return Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF1A2030),
                      Color(0xFF151A24),
                      Color(0xFF10151E),
                    ],
                  ),
                ),
              ),
              // Soft cyan / magenta bloom matching the hero border.
              Positioned(
                top: size.height * 0.1,
                left: -30,
                child: _Bloom(
                  color: const Color(0xFF22D3EE),
                  size: 280,
                  opacity: 0.28 * glow,
                ),
              ),
              Positioned(
                top: size.height * 0.16,
                right: -40,
                child: _Bloom(
                  color: const Color(0xFFE879F9),
                  size: 300,
                  opacity: 0.24 * glow,
                ),
              ),
              Positioned(
                bottom: size.height * 0.06,
                left: size.width * 0.15,
                child: _Bloom(
                  color: const Color(0xFFA5B4FC),
                  size: 260,
                  opacity: 0.18 * glow,
                ),
              ),
              Positioned(
                top: size.height * 0.35,
                left: size.width * 0.25,
                child: _Bloom(
                  color: const Color(0xFFF8FAFC),
                  size: 180,
                  opacity: 0.08 * glow,
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    FadeTransition(
                      opacity: _heroFade,
                      child: Transform.translate(
                        offset: Offset(0, _heroRise.value),
                        child: Transform.scale(
                          scale: _heroScale.value,
                          child: SizedBox(
                            width: heroWidth,
                            child: Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                // Outer neon halo behind the asset.
                                ImageFiltered(
                                  imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                                  child: Opacity(
                                    opacity: 0.35 + (_glow.value * 0.2),
                                    child: Image.asset(
                                      _heroAsset,
                                      width: heroWidth * 0.92,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                Image.asset(
                                  _heroAsset,
                                  width: heroWidth,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    FadeTransition(
                      opacity: _loaderFade,
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: 28 + MediaQuery.paddingOf(context).bottom,
                        ),
                        child: Column(
                          children: [
                            _NeonLoader(progress: _shimmer.value),
                            const SizedBox(height: 14),
                            Text(
                              'Preparing your glass',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.38),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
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

class _Bloom extends StatelessWidget {
  const _Bloom({
    required this.color,
    required this.size,
    required this.opacity,
  });

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: opacity),
        ),
      ),
    );
  }
}

class _NeonLoader extends StatelessWidget {
  const _NeonLoader({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    const width = 128.0;
    final travel = (progress * (width + 40)) - 20;
    return SizedBox(
      width: width,
      height: 2.5,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: Stack(
          children: [
            ColoredBox(color: Colors.white.withValues(alpha: 0.08)),
            Positioned(
              left: travel,
              top: 0,
              bottom: 0,
              child: Container(
                width: 42,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0x0022D3EE),
                      Color(0xFF22D3EE),
                      Color(0xFFE879F9),
                      Color(0x00E879F9),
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
