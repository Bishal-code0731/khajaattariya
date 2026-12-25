import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../payments/application/payment_provider.dart';
import '../domain/delivery_fee_estimate.dart';

/// Delivery fee per restaurant order as set by the admin. The server decides the real one.
final estimatedDeliveryFeeProvider = Provider<double>((ref) {
  final settings = ref.watch(platformSettingsProvider).valueOrNull;
  return double.tryParse(settings?['default_delivery_fee'] ?? '') ??
      kEstimatedDeliveryFeePerOrder;
});
