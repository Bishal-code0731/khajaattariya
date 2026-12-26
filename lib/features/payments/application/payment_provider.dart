import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/backend/supabase/supabase_error_mapper.dart';
import '../../../core/utils/app_logger.dart';
import '../data/supabase/supabase_payment_repository.dart';
import '../domain/models/payment_model.dart';
import '../domain/repositories/payment_repository.dart';

part 'payment_provider.g.dart';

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

enum PaymentStep { done, failed, cancelled }

/// Outcome of asking Khalti about a payment.
enum KhaltiCheckResult {
  received,

  /// Paid, but the order was cancelled or already paid: the money goes back.
  refunding,

  /// Paid, but the amount doesn't match: our team has to look at it.
  needsReview,
  pending,
  failed,

  cancelled,
}

class PaymentState {
  final bool isLoading;
  final Object? error;
  final String? khaltiPaymentUrl;
  final String? khaltiPidx;
  final bool isSuccess;

  /// Orders covered by the last checked Khalti payment.
  final List<String> khaltiOrderIds;

  const PaymentState({
    this.isLoading = false,
    this.error,
    this.khaltiPaymentUrl,
    this.khaltiPidx,
    this.isSuccess = false,
    this.khaltiOrderIds = const [],
  });

  PaymentState copyWith({
    bool? isLoading,
    Object? error,
    String? khaltiPaymentUrl,
    String? khaltiPidx,
    bool? isSuccess,
    List<String>? khaltiOrderIds,
  }) {
    return PaymentState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      khaltiPaymentUrl: khaltiPaymentUrl ?? this.khaltiPaymentUrl,
      khaltiPidx: khaltiPidx ?? this.khaltiPidx,
      isSuccess: isSuccess ?? this.isSuccess,
      khaltiOrderIds: khaltiOrderIds ?? this.khaltiOrderIds,
    );
  }
}

@Riverpod(keepAlive: true)
class PaymentNotifier extends _$PaymentNotifier {
  @override
  PaymentState build() => const PaymentState();

  /// Changes with every step and with [cancel], so that an answer nobody
  /// waits for any more is left alone.
  int _step = 0;

  int _start() {
    state = state.copyWith(isLoading: true, error: null);
    return ++_step;
  }

  /// Stops waiting. A cash order may still go through, see [placeCashOrder].
  void cancel() {
    if (!state.isLoading) return;
    _step++;
    state = state.copyWith(isLoading: false, error: null);
  }

  // KHALTI

  /// The payment page to open is then in [PaymentState.khaltiPaymentUrl].
  Future<PaymentStep> initiateKhaltiPayment(
      {required List<String> orderIds}) async {
    final step = _start();
    try {
      final session = await ref.read(paymentRepositoryProvider).initiateKhalti(
            orderIds: orderIds,
            purchaseOrderName: orderIds.length > 1
                ? 'KhajaAttariya Order (${orderIds.length} restaurants)'
                : 'KhajaAttariya Order',
          );
      if (session == null) {
        AppLogger.warning('Payment', 'khalti-initiate returned no pidx');
        throw const PaymentException(PaymentFailure.gatewayUnavailable);
      }
      if (step != _step) return PaymentStep.cancelled;
      state = state.copyWith(
          isLoading: false,
          khaltiPaymentUrl: session.paymentUrl,
          khaltiPidx: session.pidx);
      return PaymentStep.done;
    } catch (e) {
      AppLogger.warning('Payment', 'khalti initiate failed: $e');
      if (step != _step) return PaymentStep.cancelled;
      state = state.copyWith(isLoading: false, error: khaltiInitiateError(e));
      return PaymentStep.failed;
    }
  }

  /// Continues a Khalti payment started earlier, e.g. before the app was closed.
  void resumeKhalti(String pidx) => state = PaymentState(khaltiPidx: pidx);

  /// Asks Khalti (through the khalti-verify function) how the payment went.
  Future<KhaltiCheckResult> checkKhaltiPayment({required String pidx}) async {
    final step = _start();
    try {
      final check =
          await ref.read(paymentRepositoryProvider).verifyKhalti(pidx);
      if (step != _step) return KhaltiCheckResult.cancelled;

      final KhaltiCheckResult result;
      switch (check.status) {
        case 'Completed':
          result = check.refund
              ? KhaltiCheckResult.refunding
              : KhaltiCheckResult.received;
        case 'Pending':
        case 'Initiated':
          result = KhaltiCheckResult.pending;
        case 'Expired':
        case 'User canceled':
        case 'Refunded':
          result = KhaltiCheckResult.failed;
        default:
          result = KhaltiCheckResult.pending;
      }
      state = state.copyWith(
        isLoading: false,
        isSuccess: result == KhaltiCheckResult.received,
        khaltiOrderIds: check.orderIds,
      );
      return result;
    } catch (e) {
      AppLogger.warning('Payment', 'khalti check failed: $e');
      if (step != _step) return KhaltiCheckResult.cancelled;
      state = state.copyWith(isLoading: false, error: e);
      return edgeFunctionErrorCode(e) == 'amount_mismatch'
          ? KhaltiCheckResult.needsReview
          : KhaltiCheckResult.pending;
    }
  }

  // CASH

  /// [PaymentStep.done] also when it was cancelled too late: the order is placed.
  Future<PaymentStep> placeCashOrder({
    required List<String> orderIds,
    required String customerId,
  }) async {
    final step = _start();
    try {
      await ref
          .read(paymentRepositoryProvider)
          .createCashPayments(orderIds: orderIds, customerId: customerId);
      ref.invalidate(customerPaymentsProvider(customerId));
      _step++;
      state = const PaymentState();
      return PaymentStep.done;
    } catch (e) {
      AppLogger.warning('Payment', 'cash order failed: $e');
      if (step != _step) return PaymentStep.cancelled;
      state = state.copyWith(isLoading: false, error: e);
      return PaymentStep.failed;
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
