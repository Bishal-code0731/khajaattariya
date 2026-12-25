import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/entities/order_contacts.dart';
import '../../domain/repositories/order_operations_repository.dart';

class SupabaseOrderOperationsRepository implements OrderOperationsRepository {
  SupabaseOrderOperationsRepository([SupabaseClient? client])
      : _client = client ?? supabase;

  final SupabaseClient _client;

  @override
  Future<OrderContacts> fetchContacts(String orderId) async {
    final data =
        await _client.rpc('order_contacts', params: {'p_order_id': orderId});
    if (data is! Map) return const OrderContacts();
    return OrderContacts.fromMap(Map<String, dynamic>.from(data));
  }

  @override
  Future<void> cancelWithReason(String orderId, String reason) async {
    final updated = await _client
        .from('orders')
        .update({'status': 'cancelled', 'cancel_reason': reason.trim()})
        .eq('id', orderId)
        .select('id');
    if (updated.isEmpty) {
      throw const OrderAlreadyMovedOn();
    }
  }

  @override
  Future<void> adminCancel(String orderId, String reason) =>
      _client.rpc('admin_cancel_order',
          params: {'p_order_id': orderId, 'p_reason': reason.trim()});

  @override
  Future<void> adminReleaseRider(String orderId) =>
      _client.rpc('admin_release_rider', params: {'p_order_id': orderId});

  @override
  Future<void> tellRiderComing(String orderId) =>
      _client.rpc('customer_coming', params: {'p_order_id': orderId});
}
