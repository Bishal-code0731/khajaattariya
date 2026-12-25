import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/payment_model.dart';
import '../../domain/repositories/payment_repository.dart';

class SupabasePaymentRepository implements PaymentRepository {
  Future<Map<String, double>> _unpaidServerTotals(List<String> orderIds) async {
    final rows = await supabase
        .from('orders')
        .select('id, total_amount, payment_status, status')
        .inFilter('id', orderIds);
    final totals = <String, double>{};
    for (final row in rows) {
      if (row['payment_status'] == 'paid' || row['status'] == 'cancelled') {
        continue;
      }
      totals[row['id'] as String] = (row['total_amount'] as num).toDouble();
    }
    return totals;
  }

  @override
  Future<KhaltiSession?> initiateKhalti({
    required List<String> orderIds,
    required String purchaseOrderName,
    required String returnUrl,
  }) async {
    final response = await supabase.functions.invoke(
      'khalti-initiate',
      body: {
        'order_id': orderIds.first,
        'order_ids': orderIds,
        'purchase_order_name': purchaseOrderName,
        'return_url': returnUrl,
      },
    );
    final data = response.data;
    if (data is! Map ||
        data['pidx'] is! String ||
        data['payment_url'] is! String) {
      return null;
    }
    return KhaltiSession(
      pidx: data['pidx'] as String,
      paymentUrl: data['payment_url'] as String,
    );
  }

  @override
  Future<KhaltiVerification> verifyKhalti(String pidx) async {
    final response = await supabase.functions.invoke(
      'khalti-verify',
      body: {'pidx': pidx},
    );
    final data = response.data;
    if (data is! Map) return const KhaltiVerification(status: null);
    return KhaltiVerification(
      status: data['status'] as String?,
      refund: data['refund'] == true,
      orderIds: [
        for (final id in (data['order_ids'] as List?) ?? const [])
          if (id is String) id,
      ],
    );
  }

  @override
  Future<void> createCashPayments({
    required List<String> orderIds,
    required String customerId,
  }) async {
    final totals = await _unpaidServerTotals(orderIds);
    final existing = await supabase
        .from('payments')
        .select('order_id, method, status')
        .inFilter('order_id', totals.keys.toList())
        .inFilter('status', ['pending', 'completed']);
    final covered = {
      for (final p in existing)
        if (p['status'] == 'completed' || p['method'] == 'cash')
          p['order_id'] as String,
    };
    for (final orderId in totals.keys) {
      if (covered.contains(orderId)) continue;
      await supabase.from('payments').insert({
        'order_id': orderId,
        'customer_id': customerId,
        'method': 'cash',
        'status': 'pending',
        'currency': 'NPR',
      });
    }
  }

  @override
  Future<Map<String, String>> platformSettings() async {
    final data = await supabase.from('platform_settings').select();
    return {
      for (final row in (data as List))
        row['key'] as String: row['value'] as String
    };
  }

  @override
  Future<List<PaymentModel>> customerPayments(String customerId) async {
    final data = await supabase
        .from('payments')
        .select()
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);
    return (data as List)
        .map((m) => PaymentModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }
}
