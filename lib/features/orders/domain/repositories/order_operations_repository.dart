import '../entities/order_contacts.dart';

abstract class OrderOperationsRepository {
  Future<OrderContacts> fetchContacts(String orderId);

  Future<void> cancelWithReason(String orderId, String reason);

  Future<void> adminCancel(String orderId, String reason);

  Future<void> adminReleaseRider(String orderId);

  /// Lets the rider at the door know the customer is on the way.
  Future<void> tellRiderComing(String orderId);
}

class OrderAlreadyMovedOn implements Exception {
  const OrderAlreadyMovedOn();
  @override
  String toString() => 'OrderAlreadyMovedOn';
}
