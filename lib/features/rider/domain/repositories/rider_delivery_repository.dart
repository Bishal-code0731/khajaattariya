import '../entities/delivery_info.dart';

abstract class RiderDeliveryRepository {
  Future<Map<String, DeliveryInfo>> fetchDeliveryInfo(List<String> orderIds);

  Future<DateTime> markArrived(String orderId);

  Future<void> reportFailedDelivery(String orderId, String reason);
}
