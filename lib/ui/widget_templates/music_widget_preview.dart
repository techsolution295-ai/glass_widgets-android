import 'package:flutter/material.dart';

import '../../models/widget_template.dart';
import 'preview_shell.dart';
import 'style_kit.dart';

class MusicWidgetPreview extends StatelessWidget {
  const MusicWidgetPreview({super.key, required this.template});

  final WidgetTemplate template;

  @override
  Widget build(BuildContext context) {
    final cfg = template.configuration;
    final album = template.previewType == 'musicAlbum';
    return PreviewShell(
      config: cfg,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: album
            ? SizedBox(
                width: 240,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: const LinearGradient(colors: [Color(0xFF7B5CFF), Color(0xFFFF9BB3)]),
                      ),
                      child: Icon(WidgetIcons.of(cfg.iconName == 'star' ? 'music' : cfg.iconName), color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 140,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Morning mix',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: cfg.textColor, fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                          Text('Local session', style: TextStyle(color: cfg.textColor.withValues(alpha: 0.7), fontSize: 11)),
                        ],
                      ),
                    ),
                    Icon(Icons.play_arrow_rounded, color: cfg.textColor, size: 28),
                  ],
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.skip_previous_rounded, color: cfg.textColor, size: 22),
                  const SizedBox(width: 8),
                  Icon(Icons.play_arrow_rounded, color: cfg.textColor, size: 30),
                  const SizedBox(width: 8),
                  Icon(Icons.skip_next_rounded, color: cfg.textColor, size: 22),
                ],
              ),
      ),
    );
  }
}
