import '../models/delivery_position_model.dart';

abstract interface class TrackingRepository {
  Stream<DeliveryPositionModel?> watchLatestPosition(String orderId);

  Future<void> sendRiderLocation({
    required String orderId,
    required String riderId,
    required double lat,
    required double lng,
  });
}
