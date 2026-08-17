import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../ui/glass.dart';
import '../ui/motion.dart';
import '../ui/widget_card.dart';
import 'widget_detail_screen.dart';

class WidgetsScreen extends StatefulWidget {
  const WidgetsScreen({super.key, this.initialCategory, this.standalone = false});

  final WidgetCategory? initialCategory;
  final bool standalone;

  @override
  State<WidgetsScreen> createState() => _WidgetsScreenState();
}

class _WidgetsScreenState extends State<WidgetsScreen> {
  late WidgetCategory? _category = widget.initialCategory;

  @override
  Widget build(BuildContext context) {
    final items = _category == null ? WidgetCatalog.items : WidgetCatalog.byCategory(_category!);
    final body = Column(
      children: [
        FadeRise(
          child: SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                ...WidgetCategory.values.map(
                  (c) => _FilterChip(
                    label: c.label,
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: softTabTransition,
            child: GridView.builder(
              key: ValueKey(_category?.name ?? 'all'),
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return FadeRise(
                  delay: Duration(milliseconds: 30 * index.clamp(0, 10)),
                  child: PressScale(
                    onTap: () => Navigator.push(
                      context,
                      SoftPageRoute(builder: (_) => WidgetDetailScreen(item: item)),
                    ),
                    child: WidgetCard(item: item),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );

    if (!widget.standalone) return body;
    return MeshBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(_category?.label ?? 'Widgets')),
        body: SafeArea(child: body),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: selected
                ? const Color(0xFF5EEAD4).withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.05),
            border: Border.all(
              color: selected
                  ? const Color(0xFF5EEAD4).withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.1),
              width: selected ? 1.2 : 1,
            ),
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              color: selected ? const Color(0xFF5EEAD4) : Colors.white.withValues(alpha: 0.58),
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 0.2,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
