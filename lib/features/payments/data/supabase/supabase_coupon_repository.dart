import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/coupon_model.dart';
import '../../domain/repositories/coupon_repository.dart';

class SupabaseCouponRepository implements CouponRepository {
  @override
  Future<CouponModel?> findActiveCoupon(String code) async {
    final data = await supabase
        .from('coupons')
        .select()
        .eq('code', code.toUpperCase())
        .eq('is_active', true)
        .maybeSingle();
    return data == null ? null : CouponModel.fromMap(data);
  }

  @override
  Future<bool> hasCustomerUsed(
      {required String couponId, required String customerId}) async {
    final coupon = await supabase
        .from('coupons')
        .select('max_uses_per_customer')
        .eq('id', couponId)
        .single();
    final used = await supabase
        .from('coupon_usage')
        .select('orders!inner(checkout_id, status)')
        .eq('coupon_id', couponId)
        .eq('customer_id', customerId)
        .neq('orders.status', 'cancelled');
    // One checkout can hold several orders but uses the coupon once.
    final checkouts = {for (final u in used) u['orders']['checkout_id']};
    return checkouts.length >= (coupon['max_uses_per_customer'] as int? ?? 1);
  }

  @override
  Future<List<CouponModel>> allCoupons() async {
    final data = await supabase
        .from('coupons')
        .select()
        .order('created_at', ascending: false);
    return (data as List)
        .map((m) => CouponModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> createCoupon({
    required String code,
    required String discountType,
    required double discountValue,
    required double minOrderAmount,
    double? maxDiscount,
    int? maxUses,
    DateTime? validUntil,
    String? description,
  }) async {
    await supabase.from('coupons').insert({
      'code': code.toUpperCase(),
      'description': description,
      'discount_type': discountType,
      'discount_value': discountValue,
      'min_order_amount': minOrderAmount,
      'max_discount': maxDiscount,
      'max_uses': maxUses,
      'valid_until': validUntil?.toIso8601String(),
      'is_active': true,
    });
  }

  @override
  Future<void> setActive(String couponId, bool isActive) async {
    await supabase
        .from('coupons')
        .update({'is_active': isActive}).eq('id', couponId);
  }
}
