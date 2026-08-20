import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../data/quotes.dart';
import '../models/models.dart';
import '../services/native_bridge.dart';
import '../ui/gallery/widget_faces.dart';
import 'glass.dart';

class WidgetPreview extends StatelessWidget {
  const WidgetPreview({
    super.key,
    required this.item,
    required this.config,
    this.compact = false,
    this.photoPath,
    this.battery,
    this.heading = 0,
    this.nowPlaying = 'Now playing',
    this.events = const [],
    this.appLabel,
  });

  final WidgetItem item;
  final GlassConfig config;
  final bool compact;
  final String? photoPath;
  final BatteryInfo? battery;
  final double heading;
  final String nowPlaying;
  final List<CalendarEvent> events;
  final String? appLabel;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      config: config,
      padding: EdgeInsets.all(compact ? 12 : 16),
      child: DefaultTextStyle(
        style: TextStyle(
          color: config.textColor,
          fontSize: compact ? config.fontSize - 2 : config.fontSize,
        ),
        textAlign: config.alignment,
        child: _body(),
      ),
    );
  }

  Widget _body() {
    switch (item.id) {
      case 'clock_minimal':
      case 'clock_large':
        return _AnalogFace(color: config.textColor, large: item.id == 'clock_large');
      case 'clock_digital':
        if (config.look == 'led') return LedClockFace(config: config);
        return _LiveClock(format: config.time24 ? 'HH:mm' : 'h:mm', config: config);
      case 'clock_date':
        if (config.look == 'led') return LedClockFace(config: config);
        return _ClockStack(top: config.time24 ? 'HH:mm' : 'h:mm', bottom: 'EEE, MMM d', config: config);
      case 'clock_day':
        if (config.look == 'led') return LedClockFace(config: config);
        return _ClockStack(top: config.time24 ? 'HH:mm' : 'h:mm', bottom: 'EEEE', config: config);
      case 'clock_premium':
        if (config.look == 'led') return LedClockFace(config: config);
        return _ClockStack(top: config.time24 ? 'HH:mm' : 'h:mm', bottom: 'MMMM d', premium: true, config: config);
      case 'battery_percent':
        return _BatteryPercent(info: battery);
      case 'battery_circular':
        return _BatteryRing(info: battery, color: config.textColor);
      case 'battery_status':
        return _BatteryStatus(info: battery);
      case 'calendar_date':
        return const _DateTile();
      case 'calendar_month':
        return _MonthGrid(color: config.textColor);
      case 'calendar_events':
        return _EventsPreview(events: events, color: config.textColor);
      case 'photo_glass':
      case 'photo_rounded':
      case 'photo_slideshow':
        return _PhotoTile(path: photoPath, rounded: item.id != 'photo_glass');
      case 'quote_motivation':
      case 'quote_positive':
      case 'quote_wisdom':
        return _QuoteTile(quote: QuoteLibrary.forWidget(item.id));
      case 'compass_glass':
      case 'compass_minimal':
        return _CompassFace(heading: heading, color: config.textColor, minimal: item.id == 'compass_minimal');
      case 'music_glass':
      case 'music_minimal':
        return _MusicTile(title: nowPlaying, compact: item.id == 'music_minimal');
      case 'shortcut_app':
      case 'shortcut_favorite':
      case 'shortcut_quick':
        return _ShortcutTile(label: appLabel ?? 'Choose app', compact: item.id == 'shortcut_quick');
      default:
        return Text(item.name);
    }
  }
}

class LivePreviewHost extends StatefulWidget {
  const LivePreviewHost({
    super.key,
    required this.item,
    required this.config,
    this.compact = false,
    this.photoPath,
    this.appLabel,
  });

  final WidgetItem item;
  final GlassConfig config;
  final bool compact;
  final String? photoPath;
  final String? appLabel;

  @override
  State<LivePreviewHost> createState() => _LivePreviewHostState();
}

class _LivePreviewHostState extends State<LivePreviewHost> {
  BatteryInfo? _battery;
  double _heading = 0;
  String _nowPlaying = 'Now playing';
  List<CalendarEvent> _events = const [];
  StreamSubscription<double>? _headingSub;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
    if (widget.item.category == WidgetCategory.compass) {
      _headingSub = NativeBridge.heading().listen((value) {
        if (mounted) setState(() => _heading = value);
      });
    }
  }

  Future<void> _refresh() async {
    if (widget.item.category == WidgetCategory.battery) {
      final battery = await NativeBridge.battery();
      if (mounted) setState(() => _battery = battery);
    }
    if (widget.item.id == 'calendar_events') {
      final events = await NativeBridge.calendarEvents();
      if (mounted) setState(() => _events = events);
    }
    if (widget.item.category == WidgetCategory.music) {
      final title = await NativeBridge.nowPlaying();
      if (mounted) setState(() => _nowPlaying = title);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    final sub = _headingSub;
    _headingSub = null;
    sub?.cancel().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WidgetPreview(
      item: widget.item,
      config: widget.config,
      compact: widget.compact,
      photoPath: widget.photoPath,
      battery: _battery,
      heading: _heading,
      nowPlaying: _nowPlaying,
      events: _events,
      appLabel: widget.appLabel,
    );
  }
}

class _LiveClock extends StatelessWidget {
  const _LiveClock({required this.format, required this.config});

  final String format;
  final GlassConfig config;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, _) {
        return FittedBox(
          child: Text(
            DateFormat(format).format(WidgetCities.nowFor(config)),
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w300,
              letterSpacing: -1.2,
              color: DefaultTextStyle.of(context).style.color,
            ),
          ),
        );
      },
    );
  }
}

class _ClockStack extends StatelessWidget {
  const _ClockStack({required this.top, required this.bottom, required this.config, this.premium = false});

  final String top;
  final String bottom;
  final GlassConfig config;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, _) {
        final now = WidgetCities.nowFor(config);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              child: Text(
                DateFormat(top).format(now),
                style: TextStyle(
                  fontSize: premium ? 48 : 36,
                  fontWeight: premium ? FontWeight.w200 : FontWeight.w300,
                  letterSpacing: premium ? 2 : -0.8,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat(bottom).format(now),
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w500,
                color: DefaultTextStyle.of(context).style.color?.withValues(alpha: 0.75),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AnalogFace extends StatelessWidget {
  const _AnalogFace({required this.color, required this.large});

  final Color color;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, _) {
        return CustomPaint(
          painter: _AnalogPainter(DateTime.now(), color),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _AnalogPainter extends CustomPainter {
  _AnalogPainter(this.time, this.color);

  final DateTime time;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 6;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color.withValues(alpha: 0.35);
    canvas.drawCircle(center, radius, ring);
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      final inner = Offset(math.cos(angle), math.sin(angle)) * (radius - 6);
      final outer = Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawLine(center + inner, center + outer, Paint()..color = color.withValues(alpha: 0.55)..strokeWidth = 1.4);
    }
    void hand(double fraction, double length, double width) {
      final angle = fraction * 2 * math.pi - math.pi / 2;
      final end = center + Offset(math.cos(angle), math.sin(angle)) * length;
      canvas.drawLine(center, end, Paint()..color = color..strokeWidth = width..strokeCap = StrokeCap.round);
    }

    hand((time.hour % 12 + time.minute / 60) / 12, radius * 0.5, 3);
    hand((time.minute + time.second / 60) / 60, radius * 0.72, 2);
    hand(time.second / 60, radius * 0.8, 1);
    canvas.drawCircle(center, 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _AnalogPainter oldDelegate) => oldDelegate.time != time;
}

class _BatteryPercent extends StatelessWidget {
  const _BatteryPercent({required this.info});

  final BatteryInfo? info;

  @override
  Widget build(BuildContext context) {
    final percent = info?.percent ?? 0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$percent%', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w300)),
        Text(info?.charging == true ? 'Charging' : 'Battery', style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

class _BatteryRing extends StatelessWidget {
  const _BatteryRing({required this.info, required this.color});

  final BatteryInfo? info;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final percent = (info?.percent ?? 0) / 100;
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 86,
          height: 86,
          child: CircularProgressIndicator(
            value: percent,
            strokeWidth: 6,
            color: color,
            backgroundColor: color.withValues(alpha: 0.18),
          ),
        ),
        Text('${info?.percent ?? 0}%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _BatteryStatus extends StatelessWidget {
  const _BatteryStatus({required this.info});

  final BatteryInfo? info;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(info?.charging == true ? Icons.bolt_rounded : Icons.battery_std_rounded, size: 32),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${info?.percent ?? 0}%', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w300)),
              Text(info?.statusLabel ?? 'Battery', style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(DateFormat('EEE').format(now).toUpperCase(), style: const TextStyle(letterSpacing: 2, fontSize: 12)),
        Text('${now.day}', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w300, height: 1.05)),
        Text(DateFormat('MMMM').format(now), style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final days = DateUtils.getDaysInMonth(now.year, now.month);
    final start = first.weekday % 7;
    return Column(
      children: [
        Text(DateFormat('MMMM y').format(now), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
            itemCount: start + days,
            itemBuilder: (context, index) {
              if (index < start) return const SizedBox.shrink();
              final day = index - start + 1;
              final selected = day == now.day;
              return Center(
                child: Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: selected
                      ? BoxDecoration(color: color.withValues(alpha: 0.2), shape: BoxShape.circle)
                      : null,
                  child: Text('$day', style: TextStyle(fontSize: 9, fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _EventsPreview extends StatelessWidget {
  const _EventsPreview({required this.events, required this.color});

  final List<CalendarEvent> events;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final rows = events.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(DateFormat('EEEE, MMM d').format(now), style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          Text('No upcoming events', style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 13))
        else
          ...rows.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('${e.whenLabel}  ${e.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
            ),
          ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.path, required this.rounded});

  final String? path;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final radius = rounded ? 40.0 : 16.0;
    if (path == null) {
      return Center(
        child: Icon(Icons.add_photo_alternate_outlined, color: DefaultTextStyle.of(context).style.color, size: 36),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.file(File(path!), fit: BoxFit.cover, width: double.infinity, height: double.infinity),
    );
  }
}

class _QuoteTile extends StatelessWidget {
  const _QuoteTile({required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('“${quote.text}”', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(height: 1.3, fontSize: 15)),
        const SizedBox(height: 8),
        Text(quote.author, style: const TextStyle(fontSize: 12, letterSpacing: 0.6)),
      ],
    );
  }
}

class _CompassFace extends StatelessWidget {
  const _CompassFace({required this.heading, required this.color, required this.minimal});

  final double heading;
  final Color color;
  final bool minimal;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Transform.rotate(
            angle: -heading * math.pi / 180,
            child: CustomPaint(painter: _CompassPainter(color, minimal), child: const SizedBox.expand()),
          ),
        ),
        Text('${heading.round()}°', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter(this.color, this.minimal);

  final Color color;
  final bool minimal;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..color = color.withValues(alpha: 0.35)..strokeWidth = 1.2);
    final needle = Path()
      ..moveTo(c.dx, c.dy - r + 6)
      ..lineTo(c.dx - 6, c.dy + 8)
      ..lineTo(c.dx + 6, c.dy + 8)
      ..close();
    canvas.drawPath(needle, Paint()..color = color);
    if (!minimal) {
      final tp = TextPainter(
        text: TextSpan(
          text: 'N',
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - r + 8));
    }
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) => oldDelegate.color != color;
}

class _MusicTile extends StatelessWidget {
  const _MusicTile({required this.title, required this.compact});

  final String title;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!compact) Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
        if (!compact) const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.skip_previous_rounded, size: 28),
              SizedBox(width: 8),
              Icon(Icons.play_arrow_rounded, size: 36),
              SizedBox(width: 8),
              Icon(Icons.skip_next_rounded, size: 28),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({required this.label, required this.compact});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(
        children: [
          const Icon(Icons.apps_rounded),
          const SizedBox(width: 10),
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ],
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.apps_rounded, size: 32),
        const SizedBox(height: 8),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
