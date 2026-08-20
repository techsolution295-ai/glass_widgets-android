import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../ui/glass.dart';
import '../ui/widget_preview.dart';

class CustomizeScreen extends StatefulWidget {
  const CustomizeScreen({super.key, required this.item});

  final WidgetItem item;

  @override
  State<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends State<CustomizeScreen> {
  late GlassConfig _config;
  var _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _config = AppScope.of(context).configFor(widget.item);
    _ready = true;
  }

  static const _palette = <Color>[
    Color(0xFFFFFFFF),
    Color(0xFF0F172A),
    LustreColors.aqua,
    LustreColors.lilac,
    LustreColors.rose,
    LustreColors.sky,
    LustreColors.sand,
  ];

  Future<void> _save() async {
    await AppScope.of(context).saveConfig(widget.item.id, _config);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return MeshBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 12, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10, right: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Customize',
                              style: TextStyle(
                                color: const Color(0xFF5EEAD4).withValues(alpha: 0.9),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.item.name,
                              softWrap: true,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.35,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _save,
                      child: Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: const Color(0xFF5EEAD4),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            color: Color(0xFF0B1220),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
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
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white.withValues(alpha: 0.05),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                        ),
                        child: LivePreviewHost(item: widget.item, config: _config),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _sectionLabel('Glass style'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: GlassStyle.values.map((style) {
                        final selected = _config.style == style;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _config = GlassConfig.forStyle(style).copyWith(
                              fontSize: _config.fontSize,
                              alignment: _config.alignment,
                            );
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: selected
                                  ? const Color(0xFF5EEAD4).withValues(alpha: 0.16)
                                  : Colors.white.withValues(alpha: 0.05),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFF5EEAD4).withValues(alpha: 0.7)
                                    : Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                            child: Text(
                              style.label,
                              style: TextStyle(
                                color: selected ? const Color(0xFF5EEAD4) : Colors.white.withValues(alpha: 0.65),
                                fontSize: 12.5,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    _glassCard(
                      child: Column(
                        children: [
                          _slider('Transparency', _config.transparency, (v) => _config = _config.copyWith(transparency: v)),
                          _slider('Background', _config.backgroundOpacity, (v) => _config = _config.copyWith(backgroundOpacity: v)),
                          _slider('Corner round', _config.borderRadius / 48, (v) => _config = _config.copyWith(borderRadius: v * 48)),
                          _slider('Shadow', _config.shadow, (v) => _config = _config.copyWith(shadow: v)),
                          _slider('Font size', ((_config.fontSize - 12) / 28).clamp(0, 1), (v) => _config = _config.copyWith(fontSize: 12 + v * 28)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _glassCard(
                      child: Column(
                        children: [
                          _toggle('Border', _config.showBorder, (v) => _config = _config.copyWith(showBorder: v)),
                          Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
                          _toggle(
                            'Dark appearance',
                            _config.darkAppearance,
                            (v) => _config = _config.copyWith(
                              darkAppearance: v,
                              textColor: v ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _sectionLabel('Glass color'),
                    const SizedBox(height: 10),
                    _swatches(_config.glassColor, (c) => _config = _config.copyWith(glassColor: c)),
                    const SizedBox(height: 16),
                    _sectionLabel('Text color'),
                    const SizedBox(height: 10),
                    _swatches(_config.textColor, (c) => _config = _config.copyWith(textColor: c)),
                    const SizedBox(height: 16),
                    _sectionLabel('Alignment'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _alignChip(TextAlign.left, Icons.format_align_left_rounded, 'Left'),
                        const SizedBox(width: 8),
                        _alignChip(TextAlign.center, Icons.format_align_center_rounded, 'Center'),
                        const SizedBox(width: 8),
                        _alignChip(TextAlign.right, Icons.format_align_right_rounded, 'Right'),
                      ],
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

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white.withValues(alpha: 0.06),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _slider(String label, double value, void Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFF5EEAD4),
            inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
            thumbColor: const Color(0xFF5EEAD4),
            overlayColor: const Color(0xFF5EEAD4).withValues(alpha: 0.15),
          ),
          child: Slider(
            value: value.clamp(0, 1),
            onChanged: (v) => setState(() => onChanged(v)),
          ),
        ),
      ],
    );
  }

  Widget _toggle(String label, bool value, void Function(bool) onChanged) {
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
            Switch(
              value: value,
              activeThumbColor: const Color(0xFF0B1220),
              activeTrackColor: const Color(0xFF5EEAD4),
              onChanged: (v) => setState(() => onChanged(v)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _alignChip(TextAlign align, IconData icon, String label) {
    final selected = _config.alignment == align;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _config = _config.copyWith(alignment: align)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: selected ? const Color(0xFF5EEAD4).withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.05),
            border: Border.all(
              color: selected ? const Color(0xFF5EEAD4).withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? const Color(0xFF5EEAD4) : Colors.white54),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? const Color(0xFF5EEAD4) : Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _swatches(Color selected, void Function(Color) onSelect) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _palette.map((color) {
        final active = color.toARGB32() == selected.toARGB32();
        return GestureDetector(
          onTap: () => setState(() => onSelect(color)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: active ? const Color(0xFF5EEAD4) : Colors.white24,
                width: active ? 2.5 : 1,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
