import '../../../../core/errors/user_message.dart';
import '../../../../core/backend/supabase/supabase_client.dart';
import '../../../cart/domain/models/cart_state.dart';
import '../../domain/models/order_model.dart';
import '../../domain/repositories/order_repository.dart';

const _orderSelect =
    '*, restaurants(id, name, image_url, phone, latitude, longitude), order_items(*)';

class OrderRepositoryImpl implements OrderRepository {
  @override
  Future<List<OrderModel>> placeOrder({
    required CartState cart,
    required String customerId,
    String? deliveryAddress,
    String? notes,
    double? deliveryLat,
    double? deliveryLng,
    String? couponId,
    required String checkoutKey,
  }) async {
    final groupsPayload = cart.groups
        .map((group) => {
              'restaurant_id': group.restaurantId,
              'items': group.items
                  .map((cartItem) => {
                        'menu_item_id': cartItem.food.id,
                        'name': cartItem.food.name,
                        'quantity': cartItem.quantity,
                        'option_ids':
                            cartItem.options.map((o) => o.id).toList(),
                      })
                  .toList(),
            })
        .toList();

    final pinned = deliveryLat != null && deliveryLng != null;
    final rows = await supabase.rpc('place_checkout', params: {
      'p_key': checkoutKey,
      'p_delivery_address': deliveryAddress,
      'p_notes': notes,
      'p_groups': groupsPayload,
      if (pinned) ...{
        'p_delivery_lat': deliveryLat,
        'p_delivery_lng': deliveryLng,
      },
      if (couponId != null) 'p_coupon_id': couponId,
    }) as List;

    final orderIds =
        rows.map((r) => (r as Map<String, dynamic>)['id'] as String).toList();
    final orders = await getOrdersByIds(orderIds);
    return orders;
  }

  @override
  Future<List<OrderModel>> getCustomerOrders(String customerId) async {
    final data = await supabase
        .from('orders')
        .select(_orderSelect)
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);

    return (data as List)
        .map((map) => OrderModel.fromMap(map as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<OrderModel> getOrderById(String orderId) async {
    final data = await supabase
        .from('orders')
        .select(_orderSelect)
        .eq('id', orderId)
        .single();

    return OrderModel.fromMap(data);
  }

  @override
  Future<List<OrderModel>> getOrdersByIds(List<String> orderIds) async {
    if (orderIds.isEmpty) return const [];
    final data = await supabase
        .from('orders')
        .select(_orderSelect)
        .inFilter('id', orderIds)
        .order('created_at', ascending: true);
    return (data as List)
        .map((map) => OrderModel.fromMap(map as Map<String, dynamic>))
        .toList();
  }

  @override
  Stream<List<OrderModel>> watchRestaurantOrders(String restaurantId) {
    return supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('restaurant_id', restaurantId)
        .order('created_at', ascending: false)
        .limit(_ordersStreamLimit)
        .asyncMap(_hydrateOrders);
  }

  @override
  Future<Map<String, DateTime>> deliveryTimes(List<String> orderIds) async {
    if (orderIds.isEmpty) return const {};
    final rows = await supabase
        .from('order_timeline')
        .select('order_id, created_at')
        .eq('status', 'delivered')
        .inFilter('order_id', orderIds);
    return {
      for (final row in rows)
        row['order_id'] as String: DateTime.parse(row['created_at'] as String),
    };
  }

  @override
  Stream<List<OrderModel>> watchAvailableOrders() {
    return supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('status', 'ready')
        .order('created_at', ascending: false)
        .limit(_ordersStreamLimit)
        .map((data) => data.where((map) => map['rider_id'] == null).toList())
        .asyncMap(_hydrateOrders);
  }

  @override
  Stream<OrderModel?> watchRiderActiveOrder(String riderId) {
    return supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('rider_id', riderId)
        .order('created_at', ascending: false)
        .limit(_ordersStreamLimit)
        .map((data) => data
            .where((map) =>
                map['status'] == 'picked_up' ||
                map['status'] == 'assigned' ||
                map['status'] == 'confirmed' ||
                map['status'] == 'ready')
            .toList())
        .asyncMap(_hydrateOrders)
        .map((orders) => orders.isEmpty ? null : orders.first);
  }

  @override
  Future<List<OrderModel>> getRiderOrdersSince(
      String riderId, DateTime since) async {
    final rows = await supabase
        .from('orders')
        .select()
        .eq('rider_id', riderId)
        .gte('created_at', since.toIso8601String())
        .order('created_at', ascending: false)
        .limit(_ordersStreamLimit);
    return _hydrateOrders(List<Map<String, dynamic>>.from(rows));
  }

  @override
  Stream<List<OrderModel>> watchCustomerOrders(String customerId,
      {int? limit}) {
    return supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('customer_id', customerId)
        .order('created_at', ascending: false)
        .limit(limit ?? _ordersStreamLimit)
        .asyncMap(_hydrateOrders);
  }

  @override
  Stream<OrderModel?> watchOrder(String orderId) {
    return supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId)
        .asyncMap(_hydrateOrders)
        .map((orders) => orders.isEmpty ? null : orders.first);
  }

  @override
  Future<bool> hasRating(String orderId) async {
    final data = await supabase
        .from('ratings')
        .select('id')
        .eq('order_id', orderId)
        .maybeSingle();
    return data != null;
  }

  @override
  Future<void> updateStatus(String orderId, OrderStatus newStatus) async {
    // Without .select(), a 0-row update (e.g.
    final updated = await supabase
        .from('orders')
        .update({'status': _statusToString(newStatus)})
        .eq('id', orderId)
        .select('id');
    if (updated.isEmpty) {
      throw Exception(
          'Order not found or you don\'t have permission to update it.');
    }
  }

  @override
  Future<void> assignRider(String orderId, String riderId) async {
    final updated = await supabase
        .from('orders')
        .update({
          'rider_id': riderId,
          'status': 'assigned',
        })
        .eq('id', orderId)
        .isFilter('rider_id', null)
        .select('id');
    if (updated.isEmpty) {
      throw const AppError(AppErrorKind.orderTaken);
    }
  }

  @override
  Future<void> releaseDelivery(String orderId) async {
    await supabase
        .rpc('rider_release_delivery', params: {'p_order_id': orderId});
  }
}

/// Restaurant columns the order screens show (name, photo, phone, map pin).
const _restaurantColumns = 'id, name, image_url, phone, latitude, longitude';

const _ordersStreamLimit = 100;

Future<List<OrderModel>> _hydrateOrders(List<Map<String, dynamic>> rows) async {
  if (rows.isEmpty) return [];

  final orderIds = rows.map((r) => r['id'] as String).toSet().toList();
  final restaurantIds =
      rows.map((r) => r['restaurant_id'] as String).toSet().toList();

  final itemsRows = await supabase
      .from('order_items')
      .select()
      .inFilter('order_id', orderIds);
  final restaurantRows = await supabase
      .from('restaurants')
      .select(_restaurantColumns)
      .inFilter('id', restaurantIds);

  final itemsByOrder = <String, List<Map<String, dynamic>>>{};
  for (final item in itemsRows) {
    (itemsByOrder[item['order_id'] as String] ??= []).add(item);
  }
  final restaurantById = {
    for (final r in restaurantRows) r['id'] as String: r,
  };

  return rows.map((row) {
    return OrderModel.fromMap({
      ...row,
      'restaurants':
          restaurantById[row['restaurant_id']] ?? const <String, dynamic>{},
      'order_items': itemsByOrder[row['id']] ?? const [],
    });
  }).toList();
}

String _statusToString(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
      return 'pending';
    case OrderStatus.confirmed:
      return 'confirmed';
    case OrderStatus.preparing:
      return 'preparing';
    case OrderStatus.ready:
      return 'ready';
    case OrderStatus.assigned:
      return 'assigned';
    case OrderStatus.pickedUp:
      return 'picked_up';
    case OrderStatus.delivered:
      return 'delivered';
    case OrderStatus.cancelled:
      return 'cancelled';
  }
}
