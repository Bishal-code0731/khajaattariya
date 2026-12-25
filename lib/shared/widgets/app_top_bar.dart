import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/router/navigation_extensions.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'fitted_text.dart';
import 'language_toggle.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack,
    this.onBack,
    this.bottom,
    this.showLanguageToggle = false,
    this.leading,
    this.centerTitle = false,
    this.large = false,
    this.contentWidth,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// null = automatic (shown when the route can pop).
  final bool? showBack;
  final VoidCallback? onBack;
  final PreferredSizeWidget? bottom;
  final bool showLanguageToggle;
  final Widget? leading;
  final bool centerTitle;

  /// Page-title size, for pages with little else in the bar.
  final bool large;

  /// Lines the bar up with a centred page of this width on wide screens.
  final double? contentWidth;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + 4 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final back = showBack ?? canPop;
    final side = contentWidth == null
        ? 0.0
        : math.max(0.0, (MediaQuery.sizeOf(context).width - contentWidth!) / 2);
    return AppBar(
      toolbarHeight: kToolbarHeight + 4,
      automaticallyImplyLeading: false,
      centerTitle: centerTitle,
      titleSpacing: back || leading != null ? 0 : AppSpacing.lg + side,
      leadingWidth: kToolbarHeight + side,
      actionsPadding: EdgeInsets.only(right: side),
      leading: leading ??
          (back
              ? Padding(
                  padding: EdgeInsets.only(left: side),
                  child: IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: onBack ?? () => context.safeBack(),
                  ),
                )
              : null),
      title: Column(
        crossAxisAlignment:
            centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedText(title,
              maxLines: subtitle == null ? 2 : 1,
              // Tighter lines, so two of them fit with larger text.
              style: large
                  ? context.text.h1
                  : context.text.h2.copyWith(
                      height: subtitle == null ? null : (larger ? 1.1 : 1.25))),
          if (subtitle != null)
            FittedText(subtitle!,
                maxLines: 2,
                style:
                    context.text.caption.copyWith(height: larger ? 1.15 : 1.3)),
        ],
      ),
      actions: [
        ...actions,
        if (showLanguageToggle)
          const Padding(
            padding: EdgeInsets.only(left: AppSpacing.xs, right: AppSpacing.md),
            child: Center(child: LanguageToggle()),
          ),
      ],
      bottom: bottom,
    );
  }
}
