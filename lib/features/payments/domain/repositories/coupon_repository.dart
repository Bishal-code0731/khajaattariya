import '../models/coupon_model.dart';

abstract class CouponRepository {
  Future<CouponModel?> findActiveCoupon(String code);

  Future<bool> hasCustomerUsed(
      {required String couponId, required String customerId});

  Future<void> recordUsage({
    required String couponId,
    required String customerId,
    required Map<String, double> discountPerOrder,
  });

  Future<List<CouponModel>> allCoupons();

  Future<void> createCoupon({
    required String code,
    required String discountType,
    required double discountValue,
    required double minOrderAmount,
    double? maxDiscount,
    int? maxUses,
    DateTime? validUntil,
    String? description,
  });

  Future<void> setActive(String couponId, bool isActive);
}
