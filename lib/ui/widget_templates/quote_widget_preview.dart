import 'package:flutter/material.dart';

import '../../data/quotes.dart';
import '../../models/models.dart';
import '../../models/widget_template.dart';
import 'preview_shell.dart';

class QuoteWidgetPreview extends StatelessWidget {
  const QuoteWidgetPreview({super.key, required this.template});

  final WidgetTemplate template;

  @override
  Widget build(BuildContext context) {
    final quote = QuoteLibrary.forWidget(template.widgetId);
    final cfg = template.configuration;
    final dusk = template.previewType == 'quoteGradient';
    return PreviewShell(
      config: cfg,
      gradient: dusk && cfg.backgroundMode != 'gradient' && cfg.style != GlassStyle.gradient
          ? const [Color(0xFF5C4AD0), Color(0xFF2A1848)]
          : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: 240,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '“${quote.text}”',
                maxLines: 3,
                style: TextStyle(color: cfg.textColor, fontSize: 13, height: 1.3, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                quote.author,
                style: TextStyle(color: cfg.textColor.withValues(alpha: 0.7), fontSize: 11, letterSpacing: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
