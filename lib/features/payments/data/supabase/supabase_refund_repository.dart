import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/refund_model.dart';
import '../../domain/repositories/refund_repository.dart';

class SupabaseRefundRepository implements RefundRepository {
  @override
  Future<List<RefundModel>> customerRefunds(String customerId) async {
    final data = await supabase
        .from('refunds')
        .select('*, orders!inner(customer_id)')
        .eq('orders.customer_id', customerId)
        .order('created_at', ascending: false);
    return (data as List)
        .map((m) => RefundModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> allRefunds() async {
    final data = await supabase
        .from('refunds')
        .select(
            '*, orders(customer_id, total_amount, profiles!customer_id(full_name))')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<String?> completedPaymentId(String orderId) async {
    final payment = await supabase
        .from('payments')
        .select('id')
        .eq('order_id', orderId)
        .eq('status', 'completed')
        .limit(1)
        .maybeSingle();
    return payment?['id'] as String?;
  }

  @override
  Future<void> createRefund({
    required String paymentId,
    required String orderId,
    required double amount,
    String? reason,
  }) async {
    await supabase.from('refunds').insert({
      'payment_id': paymentId,
      'order_id': orderId,
      'amount': amount,
      'reason': reason,
      'status': 'pending',
    });
  }

  @override
  Future<bool> updateStatus(String refundId, String status) async {
    final updated = await supabase
        .from('refunds')
        .update({
          'status': status,
          if (status == 'processed' || status == 'rejected')
            'processed_at': DateTime.now().toIso8601String(),
        })
        .eq('id', refundId)
        .select('id');
    return updated.isNotEmpty;
  }
}
