import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../shared/widgets/work_scaffold.dart';
import '../../../orders/application/order_provider.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../payouts/application/payouts_providers.dart';
import '../../application/analytics_provider.dart';
import '../../domain/models/owner_restaurant.dart';
import '../menu_page.dart';
import '../orders_page.dart';
import '../sales_page.dart';
import '../shop_page.dart';
import 'approval_banner.dart';
import 'open_status.dart';

/// Orders / Menu / Sales / Shop.
class RestaurantDashboardShell extends ConsumerStatefulWidget {
  const RestaurantDashboardShell(
      {super.key, required this.restaurant, required this.ownerId});

  final OwnerRestaurant restaurant;
  final String ownerId;

  @override
  ConsumerState<RestaurantDashboardShell> createState() =>
      _RestaurantDashboardShellState();
}

class _RestaurantDashboardShellState
    extends ConsumerState<RestaurantDashboardShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final r = widget.restaurant;
    final s = context.s.restaurant;
    final wide = Responsive.isDesktop(context);
    final onOrders = _index == 0;
    // Orders still being paid can't be accepted yet, so they don't count.
    final newCount = ref.watch(restaurantOrdersProvider(r.id).select((a) =>
        a.valueOrNull
            ?.where((o) => o.status == OrderStatus.pending && o.paymentReady)
            .length ??
        0));
    ref.listen(
        restaurantOrdersProvider(r.id).select((a) => a.valueOrNull
            ?.where((o) => o.status == OrderStatus.delivered)
            .length), (before, now) {
      if (before == null || now == null || before == now) return;
      refreshRestaurantAnalytics(ref, r.id);
      ref.invalidate(restaurantPayoutSummaryProvider(r.id));
    });
    final tabs = [
      WorkTab(
          icon: Icons.receipt_long_outlined,
          label: s.navOrders,
          count: newCount),
      WorkTab(icon: Icons.menu_rounded, label: s.navMenu),
      WorkTab(icon: Icons.bar_chart_rounded, label: s.navSales),
      WorkTab(icon: Icons.storefront_outlined, label: s.navShop),
    ];

    return WorkScaffold(
      brand: r.name,
      title: onOrders ? r.name : tabs[_index].label,
      titleOnWide: !onOrders,
      maxWidth: wide && onOrders ? 1320 : WorkScaffold.pageWidth,
      status: wide || onOrders
          ? OpenStatusPill(restaurant: r, ownerId: widget.ownerId)
          : null,
      action: _index == 1 ? AddDishButton(restaurantId: r.id) : null,
      notice: r.approval == RestaurantApproval.approved
          ? null
          : ApprovalBanner(restaurant: r),
      tabs: tabs,
      index: _index,
      onTab: (i) => setState(() => _index = i),
      body: switch (_index) {
        0 => RestaurantOrdersPage(restaurant: r, ownerId: widget.ownerId),
        1 => RestaurantMenuPage(restaurantId: r.id),
        2 => RestaurantSalesPage(restaurant: r),
        _ => RestaurantShopPage(restaurant: r, ownerId: widget.ownerId),
      },
    );
  }
}
