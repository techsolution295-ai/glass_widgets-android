import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../models/widget_template.dart';
import 'preview_shell.dart';
import 'style_kit.dart';

class CalendarWidgetPreview extends StatelessWidget {
  const CalendarWidgetPreview({super.key, required this.template});

  final WidgetTemplate template;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final cfg = template.configuration;
    final type = template.previewType;
    final layout = cfg.selectedLayout;
    if (layout == 'month' || (layout.isEmpty && type == 'calMonth')) {
      return _Month(template: template, now: now);
    }
    if (layout == 'agenda' || (layout.isEmpty && type == 'calEvents')) {
      return _Events(template: template, now: now);
    }

    final big = type == 'calLarge';
    return PreviewShell(
      config: cfg,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cfg.showWeekday)
              Text(
                DateFormat('EEEE').format(now).toUpperCase(),
                style: WidgetFonts.apply(
                  cfg,
                  color: cfg.textColor.withValues(alpha: 0.8),
                  fontSize: big ? 11 : 9,
                  weight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
            Text(
              '${now.day}',
              style: WidgetFonts.apply(
                cfg,
                color: cfg.textColor,
                fontSize: big ? 44 : 32,
                weight: FontWeight.w700,
                height: 1.05,
              ),
            ),
            if (cfg.showMonth)
              Text(
                DateFormat('MMM').format(now),
                style: WidgetFonts.apply(cfg, color: cfg.accentColor, fontSize: big ? 14 : 12, weight: FontWeight.w600),
              ),
          ],
        ),
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month({required this.template, required this.now});

  final WidgetTemplate template;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final cfg = template.configuration;
    final days = DateUtils.getDaysInMonth(now.year, now.month);
    final start = DateTime(now.year, now.month, 1).weekday % 7;
    return PreviewShell(
      config: cfg,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Column(
        children: [
          if (cfg.showMonth)
            Text(
              DateFormat('MMMM').format(now),
              style: WidgetFonts.apply(cfg, color: cfg.textColor, fontSize: 12, weight: FontWeight.w800),
            ),
          if (cfg.showWeekday)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final d in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                    Text(d, style: TextStyle(color: cfg.textColor.withValues(alpha: 0.5), fontSize: 8, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: start + days,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
              itemBuilder: (context, index) {
                if (index < start) return const SizedBox.shrink();
                final day = index - start + 1;
                final on = day == now.day;
                return Center(
                  child: Container(
                    width: 14,
                    height: 14,
                    alignment: Alignment.center,
                    decoration: on ? BoxDecoration(color: cfg.accentColor, shape: BoxShape.circle) : null,
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 7,
                        fontWeight: on ? FontWeight.w800 : FontWeight.w500,
                        color: on ? Colors.white : cfg.textColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Events extends StatelessWidget {
  const _Events({required this.template, required this.now});

  final WidgetTemplate template;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final cfg = template.configuration;
    final color = cfg.textColor;
    return PreviewShell(
      config: cfg,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: 220,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE, MMM d').format(now),
                style: WidgetFonts.apply(cfg, color: color, fontSize: 13, weight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              _row('09:30  Focus block', color),
              _row('13:00  Walk outside', color),
              _row('18:15  Inbox zero', color),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: TextStyle(color: color.withValues(alpha: 0.75), fontSize: 11)),
    );
  }
}
