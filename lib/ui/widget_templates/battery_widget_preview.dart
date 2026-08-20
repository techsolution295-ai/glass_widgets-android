import 'package:flutter/material.dart';

import '../../models/widget_template.dart';
import '../../services/native_bridge.dart';
import 'preview_shell.dart';
import 'style_kit.dart';

class BatteryWidgetPreview extends StatefulWidget {
  const BatteryWidgetPreview({
    super.key,
    required this.template,
    this.percent,
    this.charging = false,
  });

  final WidgetTemplate template;
  final int? percent;
  final bool charging;

  @override
  State<BatteryWidgetPreview> createState() => _BatteryWidgetPreviewState();
}

class _BatteryWidgetPreviewState extends State<BatteryWidgetPreview> {
  int _percent = 76;
  bool _charging = false;
  String _status = 'On battery';

  @override
  void initState() {
    super.initState();
    if (widget.percent != null) {
      _percent = widget.percent!;
      _charging = widget.charging;
    } else {
      _load();
    }
  }

  @override
  void didUpdateWidget(covariant BatteryWidgetPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.percent != null) {
      _percent = widget.percent!;
      _charging = widget.charging;
    }
  }

  Future<void> _load() async {
    final info = await NativeBridge.battery();
    if (!mounted) return;
    setState(() {
      _percent = info.percent;
      _charging = info.charging;
      _status = info.statusLabel;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.template.configuration;
    final type = widget.template.previewType;
    final ring = type == 'batRing' || type == 'batGreen' || cfg.selectedLayout == 'circular';
    final linear = cfg.selectedLayout == 'linear';
    final icon = WidgetIcons.of(cfg.iconName == 'star' ? 'battery' : cfg.iconName);

    Widget body;
    if (type == 'batStatus' || (!ring && !linear && type == 'batStatus')) {
      body = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_charging ? Icons.bolt_rounded : icon, color: cfg.accentColor, size: 28),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cfg.showPercent)
                Text('$_percent%', style: WidgetFonts.apply(cfg, color: cfg.textColor, fontSize: 26, weight: FontWeight.w700)),
              if (cfg.showCharging)
                Text(
                  _charging ? 'Charging' : _status,
                  style: TextStyle(color: cfg.textColor.withValues(alpha: 0.7), fontSize: 11),
                ),
            ],
          ),
        ],
      );
    } else if (linear) {
      body = SizedBox(
        width: 160,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cfg.showPercent)
              Text('$_percent%', style: WidgetFonts.apply(cfg, color: cfg.textColor, fontSize: 22, weight: FontWeight.w800)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: _percent / 100,
                minHeight: 10,
                color: cfg.accentColor,
                backgroundColor: cfg.textColor.withValues(alpha: 0.18),
              ),
            ),
            if (cfg.showCharging) ...[
              const SizedBox(height: 6),
              Text(_charging ? 'Charging' : 'On battery', style: TextStyle(color: cfg.textColor.withValues(alpha: 0.7), fontSize: 11)),
            ],
          ],
        ),
      );
    } else if (ring) {
      body = SizedBox(
        width: 78,
        height: 78,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: _percent / 100,
              strokeWidth: 6,
              color: cfg.accentColor,
              backgroundColor: cfg.textColor.withValues(alpha: 0.18),
            ),
            if (cfg.showPercent)
              Text('$_percent%', style: WidgetFonts.apply(cfg, color: cfg.textColor, fontSize: 16, weight: FontWeight.w800)),
          ],
        ),
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (cfg.showPercent)
            Text('$_percent', style: WidgetFonts.apply(cfg, color: cfg.textColor, fontSize: 34, weight: FontWeight.w700, height: 1)),
          if (cfg.showPercent)
            Text('%', style: TextStyle(color: cfg.textColor.withValues(alpha: 0.7), fontSize: 12, fontWeight: FontWeight.w700)),
          if (cfg.showCharging)
            Text(_charging ? 'Charging' : 'Battery', style: TextStyle(color: cfg.accentColor, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      );
    }

    return PreviewShell(
      config: cfg,
      child: FittedBox(fit: BoxFit.scaleDown, child: body),
    );
  }
}
