import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'count_badge.dart';

class TextTab {
  const TextTab(this.label, {this.count = 0});

  final String label;

  /// Work waiting behind this tab.
  final int count;
}

/// Plain word tabs with a green line under the chosen one.
class TextTabs extends StatelessWidget {
  const TextTabs({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
    this.divider = true,
    this.height = 52,
  });

  final List<TextTab> tabs;
  final int index;
  final ValueChanged<int> onChanged;
  final bool divider;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
          border: divider ? Border(bottom: BorderSide(color: p.border)) : null),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Row(children: [
          for (final (i, tab) in tabs.indexed) _tab(context, i, tab),
        ]),
      ),
    );
  }

  Widget _tab(BuildContext context, int i, TextTab tab) {
    final p = context.palette;
    final on = i == index;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        onTap: on ? null : () => onChanged(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Container(
            constraints: BoxConstraints(minHeight: height),
            decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(
                      width: 3, color: on ? p.brand : Colors.transparent)),
            ),
            child: Row(
              children: [
                Text(tab.label,
                    style: context.text.h3
                        .copyWith(color: on ? p.brand : p.textSecondary)),
                if (tab.count > 0) ...[
                  const SizedBox(width: AppSpacing.sm),
                  CountBadge(tab.count),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
