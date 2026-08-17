import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_controller.dart';
import 'widget_preview.dart';

class WidgetCard extends StatelessWidget {
  const WidgetCard({super.key, required this.item, this.compact = true});

  final WidgetItem item;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Hero(
            tag: 'preview_${item.id}',
            child: Material(
              color: Colors.transparent,
              child: LivePreviewHost(
                item: item,
                config: app.configFor(item),
                compact: compact,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelLarge),
        Text(item.category.label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
