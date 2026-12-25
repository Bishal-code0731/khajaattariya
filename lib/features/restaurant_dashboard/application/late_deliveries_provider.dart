import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../orders/application/order_provider.dart';
import '../../orders/domain/models/order_model.dart';

/// When orders of earlier days were delivered, for the ones that may have been
/// delivered today. The order itself can't tell: a payout or a refund changes
/// its `updatedAt` too.
final lateDeliveriesProvider = FutureProvider.autoDispose
    .family<Map<String, DateTime>, String>((ref, restaurantId) async {
  final ids = ref.watch(restaurantOrdersProvider(restaurantId)
      .select((orders) => _candidates(orders.valueOrNull ?? const [])));
  if (ids.isEmpty) return const {};
  return ref.watch(orderRepositoryProvider).deliveryTimes(ids.split(','));
});

/// One string, so that nothing is read again while the ids stay the same.
String _candidates(List<OrderModel> orders) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return [
    for (final o in orders)
      if (o.status == OrderStatus.delivered &&
          o.createdAt.toLocal().isBefore(today) &&
          !(o.updatedAt ?? o.createdAt).toLocal().isBefore(today))
        o.id,
  ].join(',');
}
