import '../models/payment_model.dart';

class KhaltiSession {
  const KhaltiSession({required this.pidx, required this.paymentUrl});
  final String pidx;
  final String paymentUrl;
}

abstract class PaymentRepository {
  Future<KhaltiSession?> initiateKhalti({
    required String orderId,
    required String purchaseOrderName,
    required String returnUrl,
  });

  Future<String?> verifyKhalti(String pidx);

  Future<void> createCashPayments({
    required List<String> orderIds,
    required String customerId,
  });

  Future<Map<String, String>> platformSettings();

  Future<List<PaymentModel>> customerPayments(String customerId);
}
