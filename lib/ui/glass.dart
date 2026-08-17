import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

class MeshBackdrop extends StatelessWidget {
  const MeshBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF070B10),
                  Color(0xFF0C141C),
                  Color(0xFF0A1218),
                  Color(0xFF081018),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -60,
          right: -40,
          child: _Orb(color: const Color(0xFF5EEAD4).withValues(alpha: 0.14), size: 260),
        ),
        Positioned(
          top: 180,
          left: -80,
          child: _Orb(color: const Color(0xFF93C5FD).withValues(alpha: 0.1), size: 280),
        ),
        Positioned(
          bottom: 60,
          right: -20,
          child: _Orb(color: const Color(0xFFC4B5FD).withValues(alpha: 0.08), size: 220),
        ),
        child,
      ],
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.onTap,
    this.config,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final GlassConfig? config;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final cfg = config;
    final radiusValue = cfg?.borderRadius ?? radius;
    final fill = (cfg?.glassColor ?? Colors.white).withValues(
      alpha: cfg?.backgroundOpacity ?? (dark ? 0.12 : 0.46),
    );
    final border = (cfg?.showBorder ?? true)
        ? Border.all(color: Colors.white.withValues(alpha: dark ? 0.14 : 0.55), width: 1)
        : null;

    final panel = ClipRRect(
      borderRadius: BorderRadius.circular(radiusValue),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: (cfg?.transparency ?? 0.7) * 18 + 8,
          sigmaY: (cfg?.transparency ?? 0.7) * 18 + 8,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radiusValue),
            border: border,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: cfg?.style == GlassStyle.gradient
                  ? [
                      LustreColors.lilac.withValues(alpha: 0.28),
                      LustreColors.aqua.withValues(alpha: 0.12),
                      fill,
                    ]
                  : [
                      fill.withValues(alpha: (fill.a + 0.08).clamp(0, 1)),
                      fill,
                    ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: (cfg?.shadow ?? 0.25) * (dark ? 0.5 : 0.18)),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    if (onTap == null) return panel;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radiusValue),
        onTap: onTap,
        child: panel,
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Row(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class LustreLogo extends StatelessWidget {
  const LustreLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: _tile(LustreColors.lilac.withValues(alpha: 0.7), size * 0.72),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: _tile(LustreColors.aqua.withValues(alpha: 0.82), size * 0.72),
          ),
        ],
      ),
    );
  }

  Widget _tile(Color color, double s) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(s * 0.28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s * 0.28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
            color: color,
          ),
        ),
      ),
    );
  }
}
