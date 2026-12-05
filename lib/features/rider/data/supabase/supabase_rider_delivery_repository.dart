import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/entities/delivery_info.dart';
import '../../domain/repositories/rider_delivery_repository.dart';

class SupabaseRiderDeliveryRepository implements RiderDeliveryRepository {
  SupabaseRiderDeliveryRepository([SupabaseClient? client])
      : _client = client ?? supabase;

  final SupabaseClient _client;

  @override
  Future<Map<String, DeliveryInfo>> fetchDeliveryInfo(
      List<String> orderIds) async {
    if (orderIds.isEmpty) return const {};
    final rows = await _client
        .from('orders')
        .select(
            'id, payment_method, payment_status, restaurants(address, phone)')
        .inFilter('id', orderIds);
    return {
      for (final row in rows) row['id'] as String: _fromRow(row),
    };
  }

  @override
  Future<DateTime> markArrived(String orderId) async {
    final data = await _client
        .rpc('rider_mark_arrived', params: {'p_order_id': orderId});
    return DateTime.tryParse('$data') ?? DateTime.now();
  }

  @override
  Future<void> reportFailedDelivery(String orderId, String reason) =>
      _client.rpc('rider_report_failed_delivery',
          params: {'p_order_id': orderId, 'p_reason': reason});

  static DeliveryInfo _fromRow(Map<String, dynamic> row) {
    final restaurant = row['restaurants'] as Map<String, dynamic>? ?? const {};
    return DeliveryInfo(
      orderId: row['id'] as String,
      isCash: (row['payment_method'] as String? ?? 'cash') == 'cash',
      isPaid: row['payment_status'] == 'paid',
      restaurantAddress: restaurant['address'] as String?,
      restaurantPhone: restaurant['phone'] as String?,
    );
  }
}
