import '../../../cart/domain/models/cart_state.dart';
import '../models/order_model.dart';

abstract class OrderRepository {
  /// Places the order and its coupon together. The same [checkoutKey] never
  /// creates a second order, so a retry after a timeout is safe.
  Future<List<OrderModel>> placeOrder({
    required CartState cart,
    required String customerId,
    String? deliveryAddress,
    String? notes,
    double? deliveryLat,
    double? deliveryLng,
    String? couponId,
    required String checkoutKey,
  });

  Future<List<OrderModel>> getCustomerOrders(String customerId);

  Future<OrderModel> getOrderById(String orderId);

  /// Orders by id, e.g.
  Future<List<OrderModel>> getOrdersByIds(List<String> orderIds);

  Stream<List<OrderModel>> watchRestaurantOrders(String restaurantId);

  /// When each of these orders was delivered.
  Future<Map<String, DateTime>> deliveryTimes(List<String> orderIds);

  /// Ready orders with no rider yet.
  Stream<List<OrderModel>> watchAvailableOrders();

  Stream<OrderModel?> watchRiderActiveOrder(String riderId);

  Future<List<OrderModel>> getRiderOrdersSince(String riderId, DateTime since);

  Stream<List<OrderModel>> watchCustomerOrders(String customerId, {int? limit});

  Stream<OrderModel?> watchOrder(String orderId);

  Future<bool> hasRating(String orderId);

  Future<void> updateStatus(String orderId, OrderStatus newStatus);

  /// Throws if another rider already took the order.
  Future<void> assignRider(String orderId, String riderId);

  Future<void> releaseDelivery(String orderId);
}
