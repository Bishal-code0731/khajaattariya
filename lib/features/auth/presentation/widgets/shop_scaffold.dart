import 'package:flutter/material.dart';

import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/scenes/scene_art.dart';
import '../../../../shared/scenes/shop_scene.dart';
import '../../../../shared/widgets/language_toggle.dart';

/// The closed shop front with the login form as a card on its shutter.
class ShopScaffold extends StatelessWidget {
  const ShopScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s;
    final band = MediaQuery.paddingOf(context).top + 48;
    return Scaffold(
      backgroundColor: p.background,
      body: CustomPaint(
        painter: ShopFrontPainter(band: band, dark: context.isDark),
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Row(
                    children: [
                      if (Navigator.of(context).canPop())
                        IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          icon: const Icon(Icons.arrow_back_rounded),
                          color: SceneColors.cream,
                          onPressed: () => context.safeBack(),
                        ),
                      const Spacer(),
                      const LanguageToggle(onDark: true),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: ShopFrontPainter.stripes),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.lg,
                        AppSpacing.screenHorizontal,
                        AppSpacing.xxl),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                          minHeight:
                              box.maxHeight - AppSpacing.lg - AppSpacing.xxl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                              maxWidth: AppSpacing.maxFormWidth),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s.common.appName,
                                textAlign: TextAlign.center,
                                style: context.text.h1
                                    .copyWith(color: SceneColors.cream),
                              ),
                              Text(
                                s.auth.shopOpen,
                                textAlign: TextAlign.center,
                                style: context.text.bodyLarge
                                    .copyWith(color: SceneColors.cream),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Material(
                                color: p.surface,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusXl),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.xl),
                                  child: child,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
