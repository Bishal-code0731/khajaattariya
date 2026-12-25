import '../models/payment_model.dart';

class KhaltiSession {
  const KhaltiSession({required this.pidx, required this.paymentUrl});
  final String pidx;
  final String paymentUrl;
}

/// What Khalti says about a payment, after the server recorded it.
class KhaltiVerification {
  const KhaltiVerification({
    required this.status,
    this.refund = false,
    this.orderIds = const [],
  });
  final String? status;

  /// The money is going back, e.g. the order was already cancelled.
  final bool refund;
  final List<String> orderIds;
}

abstract class PaymentRepository {
  Future<KhaltiSession?> initiateKhalti({
    required List<String> orderIds,
    required String purchaseOrderName,
    required String returnUrl,
  });

  Future<KhaltiVerification> verifyKhalti(String pidx);

  Future<void> createCashPayments({
    required List<String> orderIds,
    required String customerId,
  });

  Future<Map<String, String>> platformSettings();

  Future<List<PaymentModel>> customerPayments(String customerId);
}
