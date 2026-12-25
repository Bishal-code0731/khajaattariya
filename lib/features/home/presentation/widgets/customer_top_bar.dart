import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../auth/application/auth_provider.dart';
import '../../../cart/application/cart_notifier.dart';
import 'customer_scaffold.dart';
import 'deliver_to_button.dart';

/// Menu of the customer pages on a laptop.
class CustomerTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const CustomerTopBar({super.key, required this.tab});

  final CustomerTab tab;

  static const double height = 76;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.customer;
    final p = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final gap = SizedBox(width: width >= 1200 ? 28 : AppSpacing.md);
    final user = ref.watch(authStateProvider).valueOrNull;
    final cart = ref.watch(cartNotifierProvider
        .select((c) => (count: c.totalItems, total: c.totalAmount)));

    Widget link(CustomerTab to, String label) => TextButton(
          onPressed: () => openCustomerTab(context, tab, to),
          style: TextButton.styleFrom(
            foregroundColor: tab == to ? p.brand : p.textPrimary,
            textStyle: context.text.labelLarge,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          ),
          child: Text(label),
        );

    return Material(
      color: p.surface,
      shape: Border(bottom: BorderSide(color: p.border)),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.widePageWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: CustomerScaffold.margin(width)),
              child: Row(
                children: [
                  InkWell(
                    onTap: () =>
                        openCustomerTab(context, tab, CustomerTab.home),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    child: Text(context.s.common.appName,
                        style: context.text.h2.copyWith(color: p.brand)),
                  ),
                  gap,
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: DeliverToButton(userId: user?.id, wide: true),
                  ),
                  gap,
                  Expanded(
                    child: AppSearchField(
                      hint: s.searchHint,
                      readOnly: true,
                      onTap: () => context.pushOnce(RouteNames.search),
                    ),
                  ),
                  gap,
                  link(CustomerTab.offers, s.navOffers),
                  link(CustomerTab.orders, s.navOrders),
                  link(CustomerTab.account,
                      user == null ? context.s.common.login : s.navAccount),
                  gap,
                  AppButton(
                    label: cart.count == 0
                        ? s.cart
                        : '${cart.count} · ${AppFormat.money(context, cart.total)}',
                    leadingIcon: Icons.shopping_bag_outlined,
                    size: AppButtonSize.medium,
                    variant: cart.count == 0
                        ? AppButtonVariant.tonal
                        : AppButtonVariant.primary,
                    expand: false,
                    onPressed: () => context.pushOnce(RouteNames.cart),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
