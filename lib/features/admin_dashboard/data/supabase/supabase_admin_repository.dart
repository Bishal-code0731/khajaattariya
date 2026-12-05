import '../../../../core/backend/supabase/supabase_client.dart';
import '../../../../core/backend/supabase/supabase_error_mapper.dart';
import '../../domain/admin_models.dart';
import '../../domain/repositories/admin_repository.dart';

List<Map<String, dynamic>> _rows(Object data) =>
    List<Map<String, dynamic>>.from(data as List);

String _startOfTodayUtc() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
}

class SupabaseAdminRepository implements AdminRepository {
  @override
  String? get currentUserId => supabase.auth.currentUser?.id;

  @override
  Future<List<AdminUser>> fetchUsers(AdminUserQuery query) async {
    var request = supabase.from('profiles').select(
        'id, full_name, phone, role, is_active, created_at, failed_deliveries');
    if (query.role != null) request = request.eq('role', query.role!);
    final text = adminUserSearchPattern(query.search);
    if (text.isNotEmpty) {
      final digits = text.replaceAll(RegExp(r'\D'), '');
      request = request.or([
        'full_name.ilike.*$text*',
        if (digits.isNotEmpty) 'phone.ilike.*$digits*',
      ].join(','));
    }
    final data = await request
        .order('created_at', ascending: false)
        .limit(adminUserPageSize);
    return _rows(data).map(AdminUser.fromMap).toList();
  }

  @override
  Future<AdminUserCounts?> fetchUserCounts() async {
    try {
      final data = await supabase.rpc('admin_user_counts');
      return AdminUserCounts.fromServer(Map<String, dynamic>.from(data as Map));
    } catch (e) {
      if (isMissingBackendFunction(e)) return null;
      rethrow;
    }
  }

  @override
  Future<List<AdminRestaurant>> fetchRestaurants() async {
    final data = await supabase
        .from('restaurants')
        .select('*, profiles!owner_id(full_name, phone)')
        .order('created_at', ascending: false);
    return _rows(data).map(AdminRestaurant.fromMap).toList();
  }

  @override
  Future<List<AdminOrder>> fetchOrders() async {
    final data = await supabase
        .from('orders')
        .select('id, status, total_amount, payment_method, created_at, '
            'restaurants(name), profiles!customer_id(full_name)')
        .order('created_at', ascending: false)
        .limit(100);
    return _rows(data).map(AdminOrder.fromMap).toList();
  }

  @override
  Future<List<AdminCoupon>> fetchCoupons() async {
    final data = await supabase
        .from('coupons')
        .select()
        .order('created_at', ascending: false);
    return _rows(data).map(AdminCoupon.fromMap).toList();
  }

  @override
  Future<List<AdminRefund>> fetchRefunds() async {
    final data = await supabase
        .from('refunds')
        .select('*, orders(total_amount, profiles!customer_id(full_name))')
        .order('created_at', ascending: false)
        .limit(200);
    return _rows(data).map(AdminRefund.fromMap).toList();
  }

  @override
  Future<List<AdminSettlement>> fetchSettlements() async {
    final data = await supabase
        .from('rider_cash_ledger')
        .select('id, rider_id, amount, status, note, created_at, confirmed_at, '
            'riders(profiles(full_name, phone))')
        .eq('entry_type', 'settlement')
        .order('created_at', ascending: false)
        .limit(200);
    return _rows(data).map(AdminSettlement.fromMap).toList();
  }

  @override
  Future<Map<String, double>> fetchRiderCash() async {
    final data = await supabase
        .from('rider_cash_balances')
        .select('rider_id, cash_in_hand');
    return {
      for (final row in _rows(data))
        row['rider_id'] as String:
            (row['cash_in_hand'] as num?)?.toDouble() ?? 0,
    };
  }

  @override
  Future<List<AdminAuditEntry>> fetchAudit() async {
    final data = await supabase
        .from('audit_logs')
        .select(
            'id, action, target_table, target_id, created_at, profiles!actor_id(full_name)')
        .order('created_at', ascending: false)
        .limit(100);
    return _rows(data).map(AdminAuditEntry.fromMap).toList();
  }

  @override
  Future<AdminOverview> fetchOverview() async {
    try {
      final data = await supabase.rpc('admin_overview');
      return AdminOverview.fromServer(Map<String, dynamic>.from(data as Map));
    } catch (e) {
      if (!isMissingBackendFunction(e)) rethrow;
    }
    return _overviewFromRows();
  }

  Future<AdminOverview> _overviewFromRows() async {
    final today = _startOfTodayUtc();
    final results = await Future.wait<Object>([
      supabase
          .from('orders')
          .select('status, total_amount')
          .gte('created_at', today),
      supabase
          .from('restaurants')
          .select('is_approved, is_active, approval_note'),
      supabase
          .from('riders')
          .select('is_approved, approval_note')
          .eq('is_approved', false),
      supabase
          .from('support_tickets')
          .select('id')
          .inFilter('status', ['open', 'in_progress']),
      supabase.from('refunds').select('id').eq('status', 'pending'),
      supabase
          .from('rider_cash_ledger')
          .select('amount')
          .eq('entry_type', 'settlement')
          .eq('status', 'pending'),
    ]);
    final orders = _rows(results[0]);
    final restaurants = _rows(results[1])
        .map((m) => AdminRestaurant.fromMap({...m, 'id': ''}))
        .toList();
    final riders = _rows(results[2]);
    final settlements = _rows(results[5]);
    final delivered = orders.where((o) => o['status'] == 'delivered');
    return AdminOverview(
      ordersToday: orders.length,
      deliveredToday: delivered.length,
      deliveredValueToday: delivered.fold<double>(
          0, (s, o) => s + ((o['total_amount'] as num?)?.toDouble() ?? 0)),
      activeRestaurants:
          restaurants.where((r) => r.queue == RestaurantQueue.active).length,
      pendingRestaurants:
          restaurants.where((r) => r.queue == RestaurantQueue.pending).length,
      pendingRiders: riders
          .where(
              (r) => (r['approval_note'] as String?)?.trim().isNotEmpty != true)
          .length,
      openTickets: _rows(results[3]).length,
      pendingRefunds: _rows(results[4]).length,
      pendingSettlements: settlements.length,
      pendingSettlementAmount: settlements.fold<double>(
          0, (s, o) => s + ((o['amount'] as num?)?.toDouble() ?? 0)),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPendingRestaurants() async {
    final data = await supabase
        .from('restaurants')
        .select('*, profiles!owner_id(full_name, phone)')
        .eq('is_approved', false)
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAuditLogs() async {
    final data = await supabase
        .from('audit_logs')
        .select('*, profiles!actor_id(full_name)')
        .order('created_at', ascending: false)
        .limit(100);
    return List<Map<String, dynamic>>.from(data);
  }

  @override
  Future<void> insertAuditLog({
    required String? actorId,
    required String action,
    required String targetTable,
    required String targetId,
    Map<String, dynamic>? data,
  }) async {
    await supabase.from('audit_logs').insert({
      'actor_id': actorId,
      'action': action,
      'target_table': targetTable,
      'target_id': targetId,
      'new_data': data,
    });
  }

  Future<bool> _update(String table, Map<String, dynamic> values, String id,
      {bool onlyPending = false}) async {
    var request = supabase.from(table).update(values).eq('id', id);
    if (onlyPending) request = request.eq('status', 'pending');
    final updated = await request.select('id');
    return updated.isNotEmpty;
  }

  @override
  Future<bool> setUserActive(String userId, bool active) =>
      _update('profiles', {'is_active': active}, userId);

  @override
  Future<bool> approveRestaurant(String restaurantId) => _update(
      'restaurants',
      {'is_approved': true, 'is_active': true, 'approval_note': null},
      restaurantId);

  @override
  Future<bool> rejectRestaurant(String restaurantId, String note) => _update(
      'restaurants',
      {'is_approved': false, 'is_active': false, 'approval_note': note},
      restaurantId);

  @override
  Future<bool> setRestaurantActive(String restaurantId, bool active) =>
      _update('restaurants', {'is_active': active}, restaurantId);

  @override
  Future<bool> setRestaurantFeatured(String restaurantId, bool featured) =>
      _update('restaurants', {'is_featured': featured}, restaurantId);

  @override
  Future<String> createCoupon(CouponDraft draft) async {
    final created = await supabase
        .from('coupons')
        .insert({...draft.toRow(), 'is_active': true})
        .select('id')
        .single();
    return created['id'] as String;
  }

  @override
  Future<bool> updateCoupon(String couponId, CouponDraft draft) =>
      _update('coupons', draft.toRow(), couponId);

  @override
  Future<bool> setCouponActive(String couponId, bool active) =>
      _update('coupons', {'is_active': active}, couponId);

  @override
  Future<void> insertTicketReply({
    required String ticketId,
    required String actorId,
    required String message,
    required bool internal,
  }) async {
    await supabase.from('support_replies').insert({
      'ticket_id': ticketId,
      'actor_id': actorId,
      'message': message,
      'is_internal': internal,
    });
  }

  @override
  Future<bool> setPendingRefundAmount(String refundId, double amount) =>
      _update('refunds', {'amount': amount}, refundId, onlyPending: true);

  @override
  Future<bool> decidePendingSettlement(String entryId,
          {required String status, required String adminId}) =>
      _update(
          'rider_cash_ledger',
          {
            'status': status,
            'confirmed_by': adminId,
            'confirmed_at': DateTime.now().toUtc().toIso8601String(),
          },
          entryId,
          onlyPending: true);

  @override
  Future<void> upsertSetting(String key, String value,
      {String? updatedBy}) async {
    await supabase.from('platform_settings').upsert({
      'key': key,
      'value': value,
      'updated_by': updatedBy,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}
