import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/backend/supabase/supabase_error_mapper.dart';
import '../../../core/utils/app_logger.dart';
import '../data/supabase/supabase_payment_repository.dart';
import '../domain/models/payment_model.dart';
import '../domain/repositories/payment_repository.dart';

part 'payment_provider.g.dart';

const _khaltiReturnUrl = 'khajaattariya://payment/khalti-callback';

final paymentRepositoryProvider =
    Provider<PaymentRepository>((ref) => SupabasePaymentRepository());

/// Why a payment step failed, so the screen can show the right translated message.
enum PaymentFailure {
  /// A pending or completed payment already exists for the order.
  alreadyInProgress,

  /// Every order of this checkout is already paid.
  alreadyPaid,

  /// The gateway didn't return a checkout link.
  gatewayUnavailable,

  /// Khalti says the payment was cancelled, expired or refunded.
  notCompleted,

  /// Khalti hasn't finished processing the payment yet.
  stillPending,
}

class PaymentException implements Exception {
  const PaymentException(this.failure);
  final PaymentFailure failure;
  @override
  String toString() => 'PaymentException(${failure.name})';
}

/// Outcome of asking Khalti about a payment.
enum KhaltiCheckResult { received, pending, failed }

class PaymentState {
  final bool isLoading;
  final Object? error;
  final String? khaltiPaymentUrl;
  final String? khaltiPidx;
  final bool isSuccess;

  const PaymentState({
    this.isLoading = false,
    this.error,
    this.khaltiPaymentUrl,
    this.khaltiPidx,
    this.isSuccess = false,
  });

  PaymentState copyWith({
    bool? isLoading,
    Object? error,
    String? khaltiPaymentUrl,
    String? khaltiPidx,
    bool? isSuccess,
  }) {
    return PaymentState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      khaltiPaymentUrl: khaltiPaymentUrl ?? this.khaltiPaymentUrl,
      khaltiPidx: khaltiPidx ?? this.khaltiPidx,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

@Riverpod(keepAlive: true)
class PaymentNotifier extends _$PaymentNotifier {
  @override
  PaymentState build() => const PaymentState();

  // KHALTI

  Future<String?> initiateKhaltiPayment(
      {required List<String> orderIds}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final session = await ref.read(paymentRepositoryProvider).initiateKhalti(
            orderId: orderIds.first,
            purchaseOrderName: orderIds.length > 1
                ? 'KhajaAttariya Order (${orderIds.length} restaurants)'
                : 'KhajaAttariya Order',
            returnUrl: _khaltiReturnUrl,
          );
      if (session == null) {
        AppLogger.warning('Payment', 'khalti-initiate returned no pidx');
        throw const PaymentException(PaymentFailure.gatewayUnavailable);
      }
      state = state.copyWith(
          isLoading: false,
          khaltiPaymentUrl: session.paymentUrl,
          khaltiPidx: session.pidx);
      return session.paymentUrl;
    } catch (e) {
      AppLogger.warning('Payment', 'khalti initiate failed: $e');
      state = state.copyWith(isLoading: false, error: khaltiInitiateError(e));
      return null;
    }
  }

  /// Asks Khalti (through the khalti-verify function) how the payment went.
  Future<KhaltiCheckResult> checkKhaltiPayment({required String pidx}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final status =
          await ref.read(paymentRepositoryProvider).verifyKhalti(pidx);

      final KhaltiCheckResult result;
      switch (status) {
        case 'Completed':
          result = KhaltiCheckResult.received;
        case 'Pending':
        case 'Initiated':
          result = KhaltiCheckResult.pending;
        default:
          result = KhaltiCheckResult.failed;
      }
      state = state.copyWith(
        isLoading: false,
        isSuccess: result == KhaltiCheckResult.received,
      );
      return result;
    } catch (e) {
      AppLogger.warning('Payment', 'khalti check failed: $e');
      state = state.copyWith(isLoading: false, error: e);
      return KhaltiCheckResult.pending;
    }
  }

  // CASH

  Future<bool> placeCashOrder({
    required List<String> orderIds,
    required String customerId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await ref
          .read(paymentRepositoryProvider)
          .createCashPayments(orderIds: orderIds, customerId: customerId);
      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } catch (e) {
      AppLogger.warning('Payment', 'cash order failed: $e');
      state = state.copyWith(isLoading: false, error: e);
      return false;
    }
  }

  void reset() => state = const PaymentState();
}

Object khaltiInitiateError(Object error) {
  if (error is PaymentException) return error;
  return switch (edgeFunctionErrorCode(error)) {
    'payment_in_progress' =>
      const PaymentException(PaymentFailure.alreadyInProgress),
    'nothing_to_pay' => const PaymentException(PaymentFailure.alreadyPaid),
    'gateway_error' ||
    'gateway_unreachable' ||
    'amount_too_small' =>
      const PaymentException(PaymentFailure.gatewayUnavailable),
    _ => error,
  };
}

// Providers

@Riverpod(keepAlive: true)
Future<Map<String, String>> platformSettings(Ref ref) =>
    ref.watch(paymentRepositoryProvider).platformSettings();

@Riverpod(keepAlive: true)
Future<List<PaymentModel>> customerPayments(Ref ref, String customerId) =>
    ref.watch(paymentRepositoryProvider).customerPayments(customerId);
