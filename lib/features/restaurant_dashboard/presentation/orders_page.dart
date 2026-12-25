import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_status_badge.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/count_badge.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../../orders/application/order_provider.dart';
import '../../orders/domain/models/order_model.dart';
import '../application/late_deliveries_provider.dart';
import '../domain/models/owner_restaurant.dart';
import 'widgets/kitchen_order.dart';
import 'widgets/open_status.dart';
import 'widgets/order_moves.dart';
import 'widgets/order_ticket.dart';

/// Today's work, oldest order first in every group.
class KitchenOrders {
  KitchenOrders(List<OrderModel> orders,
      {Map<String, DateTime> lateDeliveries = const {}, DateTime? now}) {
    final t = now ?? DateTime.now();
    final startOfToday = DateTime(t.year, t.month, t.day);
    for (final o in orders) {
      switch (o.status) {
        case OrderStatus.pending:
          fresh.add(o);
        case OrderStatus.confirmed || OrderStatus.preparing:
          cooking.add(o);
        case OrderStatus.ready || OrderStatus.assigned || OrderStatus.pickedUp:
          waiting.add(o);
        case OrderStatus.delivered || OrderStatus.cancelled:
          final at = lateDeliveries[o.id] ?? o.createdAt;
          if (!at.toLocal().isBefore(startOfToday)) done.add(o);
      }
    }
    for (final list in [fresh, cooking, waiting]) {
      list.sort((a, b) => a.paymentReady == b.paymentReady
          ? a.createdAt.compareTo(b.createdAt)
          : a.paymentReady
              ? -1
              : 1);
    }
    done.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Not accepted yet. The ones still being paid for come last.
  final fresh = <OrderModel>[];
  final cooking = <OrderModel>[];

  /// Cooked: waiting for a rider, or already with one.
  final waiting = <OrderModel>[];
  final done = <OrderModel>[];

  bool get nothingToDo => fresh.isEmpty && cooking.isEmpty && waiting.isEmpty;

  Iterable<OrderModel> get _delivered =>
      done.where((o) => o.status == OrderStatus.delivered);
  int get deliveredCount => _delivered.length;
  double get deliveredTotal =>
      _delivered.fold(0, (sum, o) => sum + o.totalAmount);
}

class RestaurantOrdersPage extends ConsumerStatefulWidget {
  const RestaurantOrdersPage(
      {super.key, required this.restaurant, required this.ownerId});

  final OwnerRestaurant restaurant;
  final String ownerId;

  @override
  ConsumerState<RestaurantOrdersPage> createState() =>
      _RestaurantOrdersPageState();
}

class _RestaurantOrdersPageState extends ConsumerState<RestaurantOrdersPage> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Keeps "Cooking for 12 min" right without new data.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String get _id => widget.restaurant.id;

  Future<void> _refresh() async =>
      ref.invalidate(restaurantOrdersProvider(_id));

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(restaurantOrdersProvider(_id));
    if (!async.hasValue) {
      return async.hasError
          ? AppErrorState(error: async.error, onRetry: _refresh)
          : const AppShimmerCardList(count: 3, itemHeight: 112);
    }
    final orders = KitchenOrders(async.value!,
        lateDeliveries:
            ref.watch(lateDeliveriesProvider(_id)).valueOrNull ?? const {});
    return RefreshIndicator(
      onRefresh: _refresh,
      child: Responsive.isDesktop(context)
          ? _board(context, orders)
          : _list(context, orders),
    );
  }

  Widget _empty(BuildContext context) {
    final s = context.s.restaurant;
    final open = widget.restaurant.isOpen;
    return AppEmptyState(
      icon: open ? Icons.soup_kitchen_outlined : Icons.storefront_outlined,
      title: open ? s.emptyOrdersTitle : s.emptyClosedTitle,
      subtitle: open ? s.emptyOrdersBody : s.emptyClosedBody,
      compact: true,
      action: open
          ? null
          : AppButton(
              label: s.openNow,
              expand: false,
              onPressed: () => showOpenStatusSheet(context,
                  restaurant: widget.restaurant, ownerId: widget.ownerId),
            ),
    );
  }

  Widget _list(BuildContext context, KitchenOrders orders) {
    final s = context.s.restaurant;
    const side = AppSpacing.screenHorizontal;
    Widget title(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(
              side, AppSpacing.md, side, AppSpacing.xs),
          child: CountedTitle(text),
        );
    List<Widget> rows(List<OrderModel> list) => [
          for (final (i, o) in list.indexed) ...[
            if (i > 0)
              Divider(
                  height: 1,
                  indent: side,
                  endIndent: side,
                  color: context.palette.border),
            KitchenOrder(key: ValueKey(o.id), order: o),
          ],
        ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (orders.nothingToDo)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxl),
            child: _empty(context),
          ),
        if (orders.fresh.isNotEmpty) ...[
          title(s.newOrders),
          for (final o in orders.fresh)
            if (o.paymentReady)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    side, AppSpacing.sm, side, AppSpacing.sm),
                child: OrderTicket(key: ValueKey(o.id), order: o),
              )
            else
              KitchenOrder(key: ValueKey(o.id), order: o),
        ],
        if (orders.cooking.isNotEmpty) ...[
          title(s.inKitchen),
          ...rows(orders.cooking),
        ],
        if (orders.waiting.isNotEmpty) ...[
          title(s.waitingForRiderTitle),
          ...rows(orders.waiting),
        ],
        const SizedBox(height: AppSpacing.sm),
        _DoneToday(orders: orders, restaurantId: _id),
      ],
    );
  }

  Widget _board(BuildContext context, KitchenOrders orders) {
    final s = context.s.restaurant;
    Widget column(String title, List<OrderModel> list, String none,
        {bool quiet = true, Widget? end, required int flex}) {
      return Expanded(
        flex: flex,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding:
              const EdgeInsets.fromLTRB(14, AppSpacing.xl, 14, AppSpacing.xxl),
          children: [
            CountedTitle(title,
                count: list.where((o) => o.paymentReady).length, quiet: quiet),
            const SizedBox(height: AppSpacing.md),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Text(none, style: context.text.secondary),
              ),
            for (final o in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: o.status == OrderStatus.pending && o.paymentReady
                    ? OrderTicket(key: ValueKey(o.id), order: o)
                    : KitchenOrder(key: ValueKey(o.id), order: o, card: true),
              ),
            if (end != null) end,
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          column(s.newOrders, orders.fresh,
              widget.restaurant.isOpen ? s.noneNew : s.emptyClosedTitle,
              quiet: false, flex: 11),
          column(s.inKitchen, orders.cooking, s.noneInKitchen, flex: 10),
          column(s.waitingForRiderTitle, orders.waiting, s.noneWaiting,
              flex: 10,
              end: _DoneToday(orders: orders, restaurantId: _id, asCard: true)),
        ],
      ),
    );
  }
}

class _DoneToday extends StatelessWidget {
  const _DoneToday(
      {required this.orders, required this.restaurantId, this.asCard = false});

  final KitchenOrders orders;
  final String restaurantId;
  final bool asCard;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.restaurant;
    final text = context.text;
    final sales = AppFormat.money(context, orders.deliveredTotal);
    final count = orders.deliveredCount;
    final content = Padding(
      padding: EdgeInsets.symmetric(
          horizontal: asCard ? 18 : AppSpacing.screenHorizontal,
          vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: asCard
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.doneTodayTitle, style: text.h3),
                      Text(s.ordersAndSales(count, sales),
                          style: text.secondary),
                    ],
                  )
                : Text(s.doneToday(count, sales), style: text.secondary),
          ),
          Icon(Icons.chevron_right_rounded, color: p.textSecondary),
        ],
      ),
    );
    void open() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => DoneOrdersPage(restaurantId: restaurantId)));
    final shape = asCard
        ? RoundedRectangleBorder(
            side: BorderSide(color: p.border),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg))
        : Border(top: BorderSide(color: p.border)) as ShapeBorder;
    return Material(
      type: MaterialType.transparency,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: open, child: content),
    );
  }
}

/// Orders of today that were delivered or cancelled.
class DoneOrdersPage extends ConsumerWidget {
  const DoneOrdersPage({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.restaurant;
    final text = context.text;
    final async = ref.watch(restaurantOrdersProvider(restaurantId));
    final done = KitchenOrders(async.valueOrNull ?? const [],
            lateDeliveries:
                ref.watch(lateDeliveriesProvider(restaurantId)).valueOrNull ??
                    const {})
        .done;
    return Scaffold(
      appBar: AppTopBar(title: s.doneTodayTitle, contentWidth: 720),
      body: !async.hasValue
          ? async.hasError
              ? AppErrorState(
                  error: async.error,
                  onRetry: () =>
                      ref.invalidate(restaurantOrdersProvider(restaurantId)))
              : const AppShimmerCardList(count: 5, itemHeight: 64)
          : done.isEmpty
              ? AppEmptyState(
                  icon: Icons.task_alt_rounded,
                  title: s.emptyDoneTitle,
                  subtitle: s.emptyDoneBody)
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                      itemCount: done.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: context.palette.border),
                      itemBuilder: (_, i) {
                        final o = done[i];
                        return InkWell(
                          onTap: () => openOrderDetails(context, o),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.screenHorizontal,
                                vertical: AppSpacing.md),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(itemsLine(o.items), style: text.h3),
                                      Text(
                                          '${AppFormat.orderCode(o.id)} · ${AppFormat.time(context, o.createdAt)}',
                                          style: text.secondary),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                        AppFormat.money(context, o.totalAmount),
                                        style: text.price),
                                    const SizedBox(height: AppSpacing.xs),
                                    AppStatusBadge(status: o.status),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
    );
  }
}
