import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/cache/keep_stream.dart';
import '../../cart/domain/models/cart_state.dart';
import '../data/supabase/order_repository_impl.dart';
import '../domain/models/order_model.dart';
import 'checkout_key.dart';
import '../domain/repositories/order_repository.dart';

part 'order_provider.g.dart';

@riverpod
OrderRepository orderRepository(Ref ref) {
  return OrderRepositoryImpl();
}

// Customer orders list (future – kept for compatibility)
@Riverpod(keepAlive: true)
Future<List<OrderModel>> customerOrders(Ref ref, String customerId) {
  return ref.watch(orderRepositoryProvider).getCustomerOrders(customerId);
}

// Single order detail (future)
@Riverpod(keepAlive: true)
Future<OrderModel> orderById(Ref ref, String orderId) {
  return ref.watch(orderRepositoryProvider).getOrderById(orderId);
}

// Restaurant incoming orders — stream for real-time updates
@riverpod
Stream<List<OrderModel>> restaurantOrders(Ref ref, String restaurantId) {
  return ref.watch(orderRepositoryProvider).watchRestaurantOrders(restaurantId);
}

// Available orders for rider (status = ready, no rider assigned)
@riverpod
Stream<List<OrderModel>> availableOrders(Ref ref) {
  return ref.watch(orderRepositoryProvider).watchAvailableOrders();
}

// Rider's active delivery
@riverpod
Stream<OrderModel?> riderActiveOrder(Ref ref, String riderId) {
  return ref.watch(orderRepositoryProvider).watchRiderActiveOrder(riderId);
}

@riverpod
Future<List<OrderModel>> riderOrdersToday(Ref ref, String riderId) async {
  final today = DateTime.now();
  final startOfDay = DateTime(today.year, today.month, today.day);
  return ref
      .watch(orderRepositoryProvider)
      .getRiderOrdersSince(riderId, startOfDay);
}

// Customer orders – real‑time stream
@riverpod
Stream<List<OrderModel>> customerOrdersStream(Ref ref, String customerId) {
  return ref.keepStream(
      ref.watch(orderRepositoryProvider).watchCustomerOrders(customerId));
}

/// The newest few orders, for the "Order again" strip on Home.
@riverpod
Stream<List<OrderModel>> recentOrders(Ref ref, String customerId) {
  return ref.keepStream(ref
      .watch(orderRepositoryProvider)
      .watchCustomerOrders(customerId, limit: 5));
}

// Single order – real‑time stream (nullable)
@riverpod
Stream<OrderModel?> orderStream(Ref ref, String orderId) {
  return ref.keepStream(ref.watch(orderRepositoryProvider).watchOrder(orderId));
}

// Checks if the current user has already rated a specific order
@Riverpod(keepAlive: true)
Future<bool> orderRating(Ref ref, String orderId) {
  return ref.watch(orderRepositoryProvider).hasRating(orderId);
}

@Riverpod(keepAlive: true)
class PlaceOrder extends _$PlaceOrder {
  @override
  AsyncValue<List<OrderModel>?> build() => const AsyncValue.data(null);

  final _keys = CheckoutKeys();

  Future<List<OrderModel>?> placeOrder({
    required CartState cart,
    required String customerId,
    String? deliveryAddress,
    String? notes,
    double? deliveryLat,
    double? deliveryLng,
    String? couponId,
  }) async {
    state = const AsyncValue.loading();
    final key = _keys.keyFor([
      customerId,
      deliveryAddress,
      notes,
      deliveryLat,
      deliveryLng,
      couponId,
      for (final g in cart.groups)
        for (final i in g.items) '${g.restaurantId}/${i.lineKey}x${i.quantity}',
    ].join('|'));
    final result = await AsyncValue.guard(
        () => ref.read(orderRepositoryProvider).placeOrder(
              cart: cart,
              customerId: customerId,
              deliveryAddress: deliveryAddress,
              notes: notes,
              deliveryLat: deliveryLat,
              deliveryLng: deliveryLng,
              couponId: couponId,
              checkoutKey: key,
            ));
    if (result.hasValue) _keys.clear();
    state = result;
    return result.valueOrNull;
  }
}

// Update order status notifier
@Riverpod(keepAlive: true)
class OrderStatusNotifier extends _$OrderStatusNotifier {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> updateStatus(String orderId, OrderStatus newStatus) =>
      _run(() => ref.read(orderRepositoryProvider).updateStatus(
            orderId,
            newStatus,
          ));

  Future<bool> assignRider(String orderId, String riderId) => _run(
      () => ref.read(orderRepositoryProvider).assignRider(orderId, riderId));

  Future<bool> releaseDelivery(String orderId) =>
      _run(() => ref.read(orderRepositoryProvider).releaseDelivery(orderId));

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncValue.loading();
    try {
      await action();
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }
}
