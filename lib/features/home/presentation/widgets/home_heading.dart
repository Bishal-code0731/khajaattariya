import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Title above a part of Home, with room for a button.
class HomeHeading extends StatelessWidget {
  const HomeHeading(
      {super.key,
      required this.title,
      required this.side,
      this.wide = false,
      this.action});

  final String title;
  final double side;
  final bool wide;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            side,
            AppSpacing.md,
            side - (action == null ? 0 : AppSpacing.md),
            wide ? AppSpacing.sm : 0),
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                    header: true,
                    child: Text(title,
                        style: wide ? context.text.h1 : context.text.h2)),
              ),
              if (action != null) action!,
            ],
          ),
        ),
      );
}
