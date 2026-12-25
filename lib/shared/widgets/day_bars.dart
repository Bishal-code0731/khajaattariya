import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Bars for the last few days, today last and in full green.
class DayBars extends StatelessWidget {
  const DayBars({
    super.key,
    required this.values,
    required this.labels,
    required this.semanticLabel,
    this.height = 120,
  }) : assert(values.length == labels.length);

  final List<double> values;

  /// An empty label leaves its day unnamed.
  final List<String> labels;
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final top = values.fold(0.0, math.max);
    final gap = values.length > 10 ? 3.0 : 10.0;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, value) in values.indexed) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: top == 0 ? 4 : math.max(4, value / top * height),
                      decoration: BoxDecoration(
                        color: i == values.length - 1 ? p.brand : p.brandSoft,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(values.length > 10
                              ? AppSpacing.xxs
                              : AppSpacing.radiusXs),
                          bottom: const Radius.circular(AppSpacing.xxs),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      height: context.text.caption.fontSize! * 1.7,
                      child: OverflowBox(
                        maxWidth: double.infinity,
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          softWrap: false,
                          textScaler: MediaQuery.textScalerOf(context)
                              .clamp(maxScaleFactor: 1.1),
                          style: i == values.length - 1
                              ? context.text.overline.copyWith(color: p.brand)
                              : context.text.caption,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
