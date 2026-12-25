import '../models/refund_model.dart';

abstract class RefundRepository {
  Future<List<RefundModel>> customerRefunds(String customerId);

  Future<List<Map<String, dynamic>>> allRefunds();

  Future<String?> completedPaymentId(String orderId);

  Future<void> createRefund({
    required String paymentId,
    required String orderId,
    required double amount,
    String? reason,
  });

  Future<bool> updateStatus(String refundId, String status);
}
