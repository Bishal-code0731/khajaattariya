import '../../../core/errors/user_message.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/supabase/supabase_refund_repository.dart';
import '../domain/models/refund_model.dart';
import '../domain/repositories/refund_repository.dart';

part 'refund_provider.g.dart';

final refundRepositoryProvider =
    Provider<RefundRepository>((ref) => SupabaseRefundRepository());

class NoRefundablePaymentException implements Exception {
  const NoRefundablePaymentException();
}

@Riverpod(keepAlive: true)
Future<List<RefundModel>> customerRefunds(Ref ref, String customerId) =>
    ref.watch(refundRepositoryProvider).customerRefunds(customerId);

@Riverpod(keepAlive: true)
Future<List<Map<String, dynamic>>> allRefunds(Ref ref) =>
    ref.watch(refundRepositoryProvider).allRefunds();

@Riverpod(keepAlive: true)
class RefundNotifier extends _$RefundNotifier {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> requestRefund({
    required String orderId,
    required double amount,
    String? reason,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(refundRepositoryProvider);
      final paymentId = await repo.completedPaymentId(orderId);
      if (paymentId == null) {
        throw const NoRefundablePaymentException();
      }
      await repo.createRefund(
        paymentId: paymentId,
        orderId: orderId,
        amount: amount,
        reason: reason,
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> updateStatus(String refundId, String status) async {
    state = const AsyncValue.loading();
    try {
      final updated = await ref
          .read(refundRepositoryProvider)
          .updateStatus(refundId, status);
      if (!updated) {
        throw const AppError(AppErrorKind.generic);
      }
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
