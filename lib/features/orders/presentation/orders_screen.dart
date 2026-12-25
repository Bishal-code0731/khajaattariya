import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/s.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../features/auth/application/auth_provider.dart';
import '../../../shared/scenes/chiya_loader.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../../home/presentation/widgets/customer_scaffold.dart';
import '../application/order_provider.dart';
import '../domain/models/order_model.dart';
import 'widgets/past_order_row.dart';
import 'widgets/running_order_card.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authStateProvider);
    final user = authAsync.valueOrNull;
    return CustomerScaffold(
      tab: CustomerTab.orders,
      title: context.s.orders.myOrders,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: CustomerScaffold.listWidth),
          child: user != null
              ? _orders(context, ref, user.id)
              : authAsync.isLoading
                  ? const AppShimmerCardList(count: 4, itemHeight: 72)
                  : AppEmptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: context.s.orders.loginTitle,
                      subtitle: context.s.orders.loginBody,
                      action: AppButton(
                        label: context.s.common.login,
                        expand: false,
                        onPressed: () => context.push(RouteNames.login),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _orders(BuildContext context, WidgetRef ref, String userId) {
    final provider = customerOrdersStreamProvider(userId);
    return ref.watch(provider).when(
          skipLoadingOnRefresh: true,
          loading: () => ChiyaLoader(
            skeleton: const AppShimmerCardList(count: 5, itemHeight: 72),
            onRetry: () => ref.invalidate(provider),
          ),
          error: (e, _) =>
              AppErrorState(error: e, onRetry: () => ref.invalidate(provider)),
          data: (orders) => RefreshIndicator(
            color: context.palette.brand,
            onRefresh: () => ref.refresh(provider.future),
            child: orders.isEmpty ? const _NoOrders() : _OrderList(orders),
          ),
        );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList(this.orders);

  final List<OrderModel> orders;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final running = orders.where((o) => o.status.isActive).toList();
    final past = orders.where((o) => !o.status.isActive).toList();
    final newestDelivered =
        past.where((o) => o.status == OrderStatus.delivered).firstOrNull;
    const side = EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        for (final order in running)
          Padding(
            padding: side.copyWith(bottom: AppSpacing.md),
            child: RunningOrderCard(key: ValueKey(order.id), order: order),
          ),
        if (past.isNotEmpty) ...[
          if (running.isNotEmpty)
            Padding(
              padding: side.copyWith(top: 14, bottom: AppSpacing.xs),
              child: Semantics(
                  header: true,
                  child: Text(context.s.orders.before, style: context.text.h2)),
            ),
          for (final (i, order) in past.indexed) ...[
            if (i > 0)
              Divider(
                  height: 1,
                  indent: AppSpacing.screenHorizontal,
                  endIndent: AppSpacing.screenHorizontal,
                  color: p.border),
            PastOrderRow(
              key: ValueKey(order.id),
              order: order,
              askForRating: order.id == newestDelivered?.id,
            ),
          ],
        ],
      ],
    );
  }
}

class _NoOrders extends StatelessWidget {
  const _NoOrders();

  @override
  Widget build(BuildContext context) {
    final o = context.s.orders;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: AppEmptyState(
            icon: Icons.shopping_bag_outlined,
            title: o.noOrdersTitle,
            subtitle: o.noOrdersBody,
            action: AppButton(
              label: o.browseRestaurants,
              expand: false,
              onPressed: () => context.go(RouteNames.home),
            ),
          ),
        ),
      ),
    );
  }
}
