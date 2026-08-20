import 'package:flutter/material.dart';

import '../gallery/gallery_theme.dart';
import '../widget_templates/style_kit.dart';

Future<Color?> showColorSheet(BuildContext context, {required Color current, required String title}) {
  return showModalBottomSheet<Color>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) => _ColorSheet(current: current, title: title),
  );
}

class _ColorSheet extends StatefulWidget {
  const _ColorSheet({required this.current, required this.title});

  final Color current;
  final String title;

  @override
  State<_ColorSheet> createState() => _ColorSheetState();
}

class _ColorSheetState extends State<_ColorSheet> {
  late HSVColor _hsv = HSVColor.fromColor(widget.current);

  @override
  Widget build(BuildContext context) {
    final color = _hsv.toColor();
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final preset in ColorPresets.all)
                GestureDetector(
                  onTap: () => Navigator.pop(context, preset.$2),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: preset.$2,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE4E4EA)),
                      boxShadow: preset.$2 == color
                          ? const [BoxShadow(color: Color(0x337B5CFF), blurRadius: 8)]
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          const Text('Custom', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Container(
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor(),
                  Colors.white,
                ],
              ),
            ),
            child: GestureDetector(
              onPanDown: (d) => _satVal(d.localPosition, const Size(double.infinity, 120)),
              onPanUpdate: (d) => _satVal(d.localPosition, const Size(double.infinity, 120)),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: GalleryColors.accent,
              thumbColor: color,
            ),
            child: Slider(
              value: _hsv.hue,
              max: 359,
              onChanged: (v) => setState(() => _hsv = _hsv.withHue(v)),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, color),
              style: FilledButton.styleFrom(backgroundColor: GalleryColors.text),
              child: const Text('Use color'),
            ),
          ),
        ],
      ),
    );
  }

  void _satVal(Offset local, Size size) {
    final box = context.findRenderObject();
    if (box is! RenderBox) return;
    setState(() {
      _hsv = _hsv.withSaturation(1).withValue((1 - (local.dy / 120).clamp(0, 1)));
    });
  }
}

Future<String?> showIconSheet(BuildContext context, {required String current}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Icon', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final icon in WidgetIcons.all)
                  GestureDetector(
                    onTap: () => Navigator.pop(context, icon.$1),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: icon.$1 == current ? GalleryColors.accentSoft : const Color(0xFFF4F5F7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon.$2, color: icon.$1 == current ? GalleryColors.accent : GalleryColors.text),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
