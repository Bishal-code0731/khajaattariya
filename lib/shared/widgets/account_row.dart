import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Plain row of an account or settings page: words, then a chevron or
/// [trailing].
class AccountRow extends StatelessWidget {
  const AccountRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.badgeCount = 0,
    this.waiting = false,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final int badgeCount;

  /// The count is work to do, so it is shown in marigold.
  final bool waiting;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    return DecoratedBox(
      decoration:
          BoxDecoration(border: Border(top: BorderSide(color: p.border))),
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.sm),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight: trailing == null ? 42 : 56,
                  minWidth: double.infinity),
              child: trailing == null
                  ? _withChevron(context)
                  : Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      children: [Text(title, style: text.bodyLarge), trailing!],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _withChevron(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.bodyLarge),
              if (subtitle != null) Text(subtitle!, style: text.secondary),
            ],
          ),
        ),
        if (badgeCount > 0) ...[
          const SizedBox(width: AppSpacing.sm),
          Badge.count(
              count: badgeCount,
              backgroundColor: waiting ? p.accent : p.brand,
              textColor: waiting ? p.onAccent : p.onBrand),
          const SizedBox(width: AppSpacing.sm),
        ],
        if (value != null) ...[
          Text(value!, style: text.secondary),
          const SizedBox(width: AppSpacing.xs),
        ],
        Icon(Icons.chevron_right_rounded, color: p.textSecondary),
      ],
    );
  }
}
