import '../admin_models.dart';

abstract class AdminRepository {
  String? get currentUserId;

  Future<List<AdminUser>> fetchUsers(AdminUserQuery query);

  Future<AdminUserCounts?> fetchUserCounts();

  Future<List<AdminRestaurant>> fetchRestaurants();

  Future<List<AdminOrder>> fetchOrders();

  Future<List<AdminCoupon>> fetchCoupons();

  Future<List<AdminRefund>> fetchRefunds();

  Future<List<AdminSettlement>> fetchSettlements();

  Future<Map<String, double>> fetchRiderCash();

  Future<List<AdminAuditEntry>> fetchAudit();

  Future<AdminOverview> fetchOverview();

  Future<List<Map<String, dynamic>>> fetchPendingRestaurants();

  Future<List<Map<String, dynamic>>> fetchAuditLogs();

  Future<void> insertAuditLog({
    required String? actorId,
    required String action,
    required String targetTable,
    required String targetId,
    Map<String, dynamic>? data,
  });

  Future<bool> setUserActive(String userId, bool active);

  Future<bool> approveRestaurant(String restaurantId);

  Future<bool> rejectRestaurant(String restaurantId, String note);

  Future<bool> setRestaurantActive(String restaurantId, bool active);

  Future<bool> setRestaurantFeatured(String restaurantId, bool featured);

  Future<String> createCoupon(CouponDraft draft);

  Future<bool> updateCoupon(String couponId, CouponDraft draft);

  Future<bool> setCouponActive(String couponId, bool active);

  Future<void> insertTicketReply({
    required String ticketId,
    required String actorId,
    required String message,
    required bool internal,
  });

  Future<bool> setPendingRefundAmount(String refundId, double amount);

  Future<bool> decidePendingSettlement(String entryId,
      {required String status, required String adminId});

  Future<void> upsertSetting(String key, String value, {String? updatedBy});
}
