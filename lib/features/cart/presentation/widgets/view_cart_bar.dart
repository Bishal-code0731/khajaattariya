import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../application/cart_notifier.dart';

class ViewCartBar extends ConsumerWidget {
  const ViewCartBar({super.key, this.safeArea = true});

  /// Pad for the system gesture area (false when a nav bar sits below).
  final bool safeArea;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartNotifierProvider.select((c) => c.totalItems));
    final total = ref.watch(cartNotifierProvider.select((c) => c.totalAmount));
    final p = context.palette;
    final s = context.s.customer;

    final bar = AnimatedSwitcher(
      duration: AppMotion.normal,
      switchInCurve: AppMotion.curve,
      transitionBuilder: (child, anim) =>
          SizeTransition(sizeFactor: anim, axisAlignment: -1, child: child),
      child: count == 0
          ? const SizedBox(width: double.infinity, key: ValueKey('empty'))
          : Padding(
              key: const ValueKey('bar'),
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Semantics(
                    button: true,
                    label: s.viewCartSemantics(
                        count, AppFormat.money(context, total)),
                    excludeSemantics: true,
                    child: Material(
                      color: p.brand,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        onTap: () => context.pushOnce(RouteNames.cart),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: AppSpacing.sm),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text('${s.viewCart} · $count',
                                      style: context.text.labelLarge
                                          .copyWith(color: p.onBrand)),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(AppFormat.money(context, total),
                                    style: context.text.labelLarge
                                        .copyWith(color: p.onBrand)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
    return safeArea && count > 0 ? SafeArea(top: false, child: bar) : bar;
  }
}
