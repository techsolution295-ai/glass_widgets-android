import 'package:flutter/material.dart';

import '../../models/models.dart';

class PreviewShell extends StatelessWidget {
  const PreviewShell({
    super.key,
    required this.config,
    required this.child,
    this.gradient,
    this.padding = const EdgeInsets.all(12),
  });

  final GlassConfig config;
  final Widget child;
  final List<Color>? gradient;
  final EdgeInsets padding;

  Alignment get _begin => switch (config.gradientDirection) {
        'tb' => Alignment.topCenter,
        'lr' => Alignment.centerLeft,
        _ => Alignment.topLeft,
      };

  Alignment get _end => switch (config.gradientDirection) {
        'tb' => Alignment.bottomCenter,
        'lr' => Alignment.centerRight,
        _ => Alignment.bottomRight,
      };

  @override
  Widget build(BuildContext context) {
    final transparent = config.backgroundMode == 'transparent';
    final useGradient = !transparent &&
        (gradient != null || config.backgroundMode == 'gradient' || config.style == GlassStyle.gradient);
    final colors = gradient ?? [config.glassColor, config.gradientEnd];
    final alpha = transparent ? 0.0 : config.backgroundOpacity.clamp(0.0, 1.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(config.borderRadius.clamp(8, 40)),
        gradient: useGradient
            ? LinearGradient(
                begin: _begin,
                end: _end,
                colors: colors.map((c) => c.withValues(alpha: alpha)).toList(),
              )
            : null,
        color: useGradient ? null : config.glassColor.withValues(alpha: alpha),
        border: config.showBorder
            ? Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000).withValues(alpha: config.shadow.clamp(0, 0.5)),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
