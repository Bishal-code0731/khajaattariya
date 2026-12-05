import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/delivery_position_model.dart';
import '../../domain/repositories/tracking_repository.dart';

class SupabaseTrackingRepository implements TrackingRepository {
  @override
  Stream<DeliveryPositionModel?> watchLatestPosition(String orderId) => supabase
      .from('delivery_tracking')
      .stream(primaryKey: ['id'])
      .eq('order_id', orderId)
      .order('recorded_at', ascending: false)
      .limit(1)
      .map((rows) =>
          rows.isEmpty ? null : DeliveryPositionModel.fromMap(rows.first));

  @override
  Future<void> sendRiderLocation({
    required String orderId,
    required String riderId,
    required double lat,
    required double lng,
  }) async {
    await supabase.from('delivery_tracking').insert({
      'order_id': orderId,
      'rider_id': riderId,
      'lat': lat,
      'lng': lng,
    });
  }
}
