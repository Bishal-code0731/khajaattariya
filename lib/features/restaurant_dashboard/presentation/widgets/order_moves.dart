import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../orders/application/order_operations_providers.dart';
import '../../../orders/application/order_provider.dart';
import '../../../orders/domain/repositories/order_operations_repository.dart';
import '../../../orders/domain/models/order_item_model.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../orders/presentation/widgets/cancel_reason_sheet.dart';

/// The next step a restaurant can take with an order.
({OrderStatus to, String label})? nextKitchenStep(
    BuildContext context, OrderModel order) {
  final s = context.s.restaurant;
  return switch (order.status) {
    OrderStatus.pending when order.paymentReady => (
        to: OrderStatus.confirmed,
        label: s.accept
      ),
    OrderStatus.confirmed => (to: OrderStatus.preparing, label: s.startCooking),
    OrderStatus.preparing => (to: OrderStatus.ready, label: s.foodReady),
    _ => null,
  };
}

/// "1 Veg Thali (Large), 2 Milk Tea"
String itemsLine(List<OrderItemModel> items) => [
      for (final i in items)
        '${i.quantity} ${i.name}'
            '${i.optionNames.isEmpty ? '' : ' (${i.optionNames.join(', ')})'}',
    ].join(', ');

/// Where the order stands: "Cooking for 12 min", "Ramesh is coming to collect".
String kitchenStateLine(BuildContext context, WidgetRef ref, OrderModel order) {
  final s = context.s.restaurant;
  final waited = AppFormat.waited(context, order.updatedAt ?? order.createdAt);
  String? rider() {
    if (order.riderId == null) return null;
    final name = ref
        .watch(orderContactsProvider(order.id, order.riderId))
        .valueOrNull
        ?.rider
        ?.name
        .trim();
    return name == null || name.isEmpty ? null : name.split(' ').first;
  }

  switch (order.status) {
    case OrderStatus.pending:
      return context.s.ops.awaitingPayment;
    case OrderStatus.confirmed:
      return s.acceptedAgo(waited);
    case OrderStatus.preparing:
      return s.cookingFor(waited);
    case OrderStatus.ready:
      return s.readyFor(waited);
    case OrderStatus.assigned:
      final name = rider();
      return name == null ? s.riderComing : s.riderNameComing(name);
    case OrderStatus.pickedUp:
      final name = rider();
      return name == null ? s.withRider : s.withRiderName(name);
    case OrderStatus.delivered || OrderStatus.cancelled:
      return AppFormat.time(context, order.createdAt);
  }
}

void openOrderDetails(BuildContext context, OrderModel order) =>
    context.pushOnce('${RouteNames.orderDetail}/${order.id}');

/// Moves an order on, or cancels it with a reason.
mixin OrderMoves<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  OrderStatus? moving;

  Future<bool> moveOrder(OrderModel order, OrderStatus next) async {
    if (moving != null) return false;
    final s = context.s.restaurant;
    setState(() => moving = next);
    final ok = await ref
        .read(orderStatusNotifierProvider.notifier)
        .updateStatus(order.id, next);
    if (!mounted) return ok;
    setState(() => moving = null);
    if (ok) {
      AppSnackbar.success(
          context,
          switch (next) {
            OrderStatus.confirmed => s.acceptedToast,
            OrderStatus.preparing => s.preparingToast,
            _ => s.readyToast,
          });
    } else {
      AppSnackbar.error(context, ref.read(orderStatusNotifierProvider).error);
    }
    return ok;
  }

  Future<bool> cancelOrder(OrderModel order) async {
    if (moving != null) return false;
    final s = context.s.restaurant;
    final declined = order.status == OrderStatus.pending;
    final reason = await CancelReasonSheet.show(context,
        actor: CancelActor.restaurant, decline: declined);
    if (reason == null || !mounted) return false;
    setState(() => moving = OrderStatus.cancelled);
    var done = false;
    try {
      await ref
          .read(orderOperationsRepositoryProvider)
          .cancelWithReason(order.id, reason);
      done = true;
      if (mounted) {
        AppSnackbar.success(
            context, declined ? s.rejectedToast : s.cancelledToast);
      }
    } on OrderAlreadyMovedOn {
      if (mounted) AppSnackbar.error(context, context.s.ops.orderMovedOn);
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => moving = null);
    }
    return done;
  }
}
