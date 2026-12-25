import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Small round count. Marigold when somebody has to act, otherwise quiet.
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key, this.quiet = false});

  final int count;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: ShapeDecoration(
          color: quiet ? p.surfaceAlt : p.accent, shape: const StadiumBorder()),
      child: Text('$count',
          textAlign: TextAlign.center,
          style: context.text.overline.copyWith(
              height: 1.35, color: quiet ? p.textSecondary : p.onAccent)),
    );
  }
}

/// Section title with a count beside it.
class CountedTitle extends StatelessWidget {
  const CountedTitle(this.title,
      {super.key, this.count = 0, this.quiet = false});

  final String title;
  final int count;
  final bool quiet;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Flexible(
            child: Semantics(
                header: true, child: Text(title, style: context.text.h2)),
          ),
          if (count > 0) ...[
            const SizedBox(width: AppSpacing.sm),
            CountBadge(count, quiet: quiet),
          ],
        ],
      );
}
