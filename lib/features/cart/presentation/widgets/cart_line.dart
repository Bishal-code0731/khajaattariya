import 'package:flutter/material.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// One row of the cart below the food: icon, words, and a chevron or [action].
class CartLine extends StatelessWidget {
  const CartLine({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Padding(
            padding: EdgeInsets.symmetric(
                vertical: subtitle == null ? AppSpacing.sm : AppSpacing.lg),
            child: Row(
              children: [
                Icon(icon, color: p.textPrimary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: subtitle == null ? text.bodyLarge : text.h3),
                      if (subtitle != null)
                        Text(subtitle!, style: text.secondary),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (action != null)
                  action!
                else if (onTap != null)
                  Icon(Icons.chevron_right_rounded, color: p.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
