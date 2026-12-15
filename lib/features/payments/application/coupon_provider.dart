import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/supabase/supabase_coupon_repository.dart';
import '../domain/models/coupon_model.dart';
import '../domain/repositories/coupon_repository.dart';

part 'coupon_provider.g.dart';

final couponRepositoryProvider =
    Provider<CouponRepository>((ref) => SupabaseCouponRepository());

@Riverpod(keepAlive: true)
class CouponValidation extends _$CouponValidation {
  @override
  AsyncValue<CouponModel?> build() => const AsyncValue.data(null);

  Future<CouponModel?> validateCoupon({
    required String code,
    required double orderTotal,
    required String customerId,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(couponRepositoryProvider);
      final coupon = await repo.findActiveCoupon(code);
      if (coupon == null) throw const CouponProblem(CouponProblemKind.notFound);
      if (coupon.isExpired) {
        throw const CouponProblem(CouponProblemKind.expired);
      }
      if (coupon.isFull) throw const CouponProblem(CouponProblemKind.full);
      if (orderTotal < coupon.minOrderAmount) {
        throw CouponProblem(CouponProblemKind.belowMinimum,
            minOrderAmount: coupon.minOrderAmount);
      }
      final used = await repo.hasCustomerUsed(
          couponId: coupon.id, customerId: customerId);
      if (used) throw const CouponProblem(CouponProblemKind.alreadyUsed);
      state = AsyncValue.data(coupon);
      return coupon;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  void clear() => state = const AsyncValue.data(null);

  void checkMinimum(double orderTotal) {
    final coupon = state.valueOrNull;
    if (coupon == null || orderTotal >= coupon.minOrderAmount) return;
    state = AsyncValue.error(
        CouponProblem(CouponProblemKind.belowMinimum,
            minOrderAmount: coupon.minOrderAmount),
        StackTrace.current);
  }

  Future<void> recordUsage({
    required String couponId,
    required String customerId,
    required String orderId,
    required double discountApplied,
  }) =>
      ref.read(couponRepositoryProvider).recordUsage(
        couponId: couponId,
        customerId: customerId,
        discountPerOrder: {orderId: discountApplied},
      );

  Future<void> recordUsageForOrders({
    required String couponId,
    required String customerId,
    required Map<String, double> discountPerOrder,
  }) =>
      ref.read(couponRepositoryProvider).recordUsage(
            couponId: couponId,
            customerId: customerId,
            discountPerOrder: discountPerOrder,
          );
}

@Riverpod(keepAlive: true)
Future<List<CouponModel>> allCoupons(Ref ref) =>
    ref.watch(couponRepositoryProvider).allCoupons();

@Riverpod(keepAlive: true)
class CreateCoupon extends _$CreateCoupon {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> create({
    required String code,
    required String discountType,
    required double discountValue,
    required double minOrderAmount,
    double? maxDiscount,
    int? maxUses,
    DateTime? validUntil,
    String? description,
  }) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(couponRepositoryProvider).createCoupon(
            code: code,
            discountType: discountType,
            discountValue: discountValue,
            minOrderAmount: minOrderAmount,
            maxDiscount: maxDiscount,
            maxUses: maxUses,
            validUntil: validUntil,
            description: description,
          );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> toggleActive(String couponId, bool newValue) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(couponRepositoryProvider).setActive(couponId, newValue);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
