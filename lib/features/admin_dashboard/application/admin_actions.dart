import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../payments/application/coupon_provider.dart';
import '../../payments/application/payment_provider.dart';
import '../../payments/application/refund_provider.dart';
import '../../rider/application/rider_provider.dart';
import '../../support/application/support_provider.dart';
import '../../support/domain/models/ticket_model.dart';
import '../domain/admin_models.dart';
import '../domain/repositories/admin_repository.dart';
import 'admin_providers.dart';
import 'admin_queries.dart';

class AdminUpdateRejected implements Exception {
  const AdminUpdateRejected();
}

class AdminActions {
  AdminActions(this._ref);
  final Ref _ref;

  AdminRepository get _repo => _ref.read(adminRepositoryProvider);

  String get _adminId {
    final id = _repo.currentUserId;
    if (id == null) throw StateError('Not signed in');
    return id;
  }

  Future<void> _audit(String action, String table, String targetId,
      [Map<String, dynamic>? data]) async {
    await _repo.insertAuditLog(
      actorId: _adminId,
      action: action,
      targetTable: table,
      targetId: targetId,
      data: data,
    );
    _ref.invalidate(adminAuditProvider);
  }

  void _ensure(bool updated) {
    if (!updated) throw const AdminUpdateRejected();
  }

  Future<void> _delegate(Future<bool> Function() call,
      ProviderListenable<AsyncValue<void>> state) async {
    final ok = await call();
    if (!ok) throw _ref.read(state).error ?? const AdminUpdateRejected();
  }

  Future<void> setUserActive(String userId, bool active) async {
    if (userId == _adminId) throw const AdminUpdateRejected();
    _ensure(await _repo.setUserActive(userId, active));
    await _audit(active ? 'unban_user' : 'ban_user', 'profiles', userId,
        {'is_active': active});
    _ref.invalidate(adminUsersProvider);
  }

  Future<void> approveRestaurant(String id) async {
    final n = _ref.read(restaurantApprovalNotifierProvider.notifier);
    await _delegate(() => n.approve(id), restaurantApprovalNotifierProvider);
    _afterRestaurantChange();
  }

  Future<void> rejectRestaurant(String id, String note) async {
    final n = _ref.read(restaurantApprovalNotifierProvider.notifier);
    await _delegate(
        () => n.reject(id, note), restaurantApprovalNotifierProvider);
    _afterRestaurantChange();
  }

  Future<void> setRestaurantActive(String id, bool active) async {
    _ensure(await _repo.setRestaurantActive(id, active));
    await _audit(active ? 'activate_restaurant' : 'deactivate_restaurant',
        'restaurants', id, {'is_active': active});
    _afterRestaurantChange();
  }

  Future<void> setRestaurantFeatured(String id, bool featured) async {
    _ensure(await _repo.setRestaurantFeatured(id, featured));
    await _audit(featured ? 'feature_restaurant' : 'unfeature_restaurant',
        'restaurants', id, {'is_featured': featured});
    _afterRestaurantChange();
  }

  void _afterRestaurantChange() {
    _ref.invalidate(adminRestaurantsProvider);
    _ref.invalidate(adminOverviewProvider);
    _ref.invalidate(adminAuditProvider);
  }

  Future<void> approveRider(String riderId) async {
    final n = _ref.read(riderApprovalNotifierProvider.notifier);
    await _delegate(
        () => n.approveRider(riderId), riderApprovalNotifierProvider);
    await _audit('approve_rider', 'riders', riderId, {'is_approved': true});
    _ref.invalidate(allRidersProvider);
    _ref.invalidate(adminOverviewProvider);
  }

  Future<void> rejectRider(String riderId, String note) async {
    final n = _ref.read(riderApprovalNotifierProvider.notifier);
    await _delegate(
        () => n.rejectRider(riderId, note), riderApprovalNotifierProvider);
    await _audit('reject_rider', 'riders', riderId,
        {'is_approved': false, 'note': note});
    _ref.invalidate(allRidersProvider);
    _ref.invalidate(adminOverviewProvider);
  }

  Future<void> saveCoupon(CouponDraft draft, {String? couponId}) async {
    final row = draft.toRow();
    if (couponId == null) {
      final createdId = await _repo.createCoupon(draft);
      await _audit(
          'create_coupon', 'coupons', createdId, {'code': row['code']});
    } else {
      _ensure(await _repo.updateCoupon(couponId, draft));
      await _audit('update_coupon', 'coupons', couponId, {'code': row['code']});
    }
    _ref.invalidate(adminCouponsProvider);
    _ref.invalidate(allCouponsProvider);
  }

  Future<void> setCouponActive(String couponId, bool active) async {
    _ensure(await _repo.setCouponActive(couponId, active));
    await _audit(active ? 'enable_coupon' : 'disable_coupon', 'coupons',
        couponId, {'is_active': active});
    _ref.invalidate(adminCouponsProvider);
    _ref.invalidate(allCouponsProvider);
  }

  Future<void> replyToTicket(TicketModel ticket, String message,
      {bool internal = false}) async {
    await _repo.insertTicketReply(
      ticketId: ticket.id,
      actorId: _adminId,
      message: message,
      internal: internal,
    );
    await _audit(
        'reply_ticket', 'support_tickets', ticket.id, {'internal': internal});
    if (!internal && ticket.status == TicketStatus.open) {
      await setTicketStatus(ticket.id, TicketStatus.inProgress);
    }
    _ref.invalidate(ticketRepliesProvider(ticket.id));
  }

  Future<void> setTicketStatus(String ticketId, TicketStatus status) async {
    final n = _ref.read(supportActionsProvider.notifier);
    await _delegate(
        () => n.updateStatus(ticketId, status), supportActionsProvider);
    await _audit('update_ticket_status', 'support_tickets', ticketId,
        {'status': status.dbValue});
    _ref.invalidate(allTicketsProvider);
    _ref.invalidate(adminOverviewProvider);
  }

  Future<void> decideRefund(String refundId,
      {required bool approve, double? amount}) async {
    final status = approve ? 'approved' : 'rejected';
    if (approve && amount != null) {
      _ensure(await _repo.setPendingRefundAmount(refundId, amount));
    }
    final n = _ref.read(refundNotifierProvider.notifier);
    await _delegate(
        () => n.updateStatus(refundId, status), refundNotifierProvider);
    await _audit(approve ? 'approve_refund' : 'reject_refund', 'refunds',
        refundId, {'status': status, if (amount != null) 'amount': amount});
    _ref.invalidate(adminRefundsProvider);
    _ref.invalidate(allRefundsProvider);
    _ref.invalidate(adminOverviewProvider);
  }

  Future<void> markRefundProcessed(String refundId) async {
    final n = _ref.read(refundNotifierProvider.notifier);
    await _delegate(
        () => n.updateStatus(refundId, 'processed'), refundNotifierProvider);
    await _audit(
        'process_refund', 'refunds', refundId, {'status': 'processed'});
    _ref.invalidate(adminRefundsProvider);
    _ref.invalidate(allRefundsProvider);
    _ref.invalidate(adminOverviewProvider);
  }

  Future<void> decideSettlement(String entryId, {required bool confirm}) async {
    final status = confirm ? 'confirmed' : 'rejected';
    _ensure(await _repo.decidePendingSettlement(entryId,
        status: status, adminId: _adminId));
    await _audit(confirm ? 'confirm_settlement' : 'reject_settlement',
        'rider_cash_ledger', entryId, {'status': status});
    _ref.invalidate(adminSettlementsProvider);
    _ref.invalidate(adminRiderCashProvider);
    _ref.invalidate(adminOverviewProvider);
  }

  Future<void> saveSettings(Map<String, String> changed) async {
    final n = _ref.read(platformSettingsNotifierProvider.notifier);
    for (final entry in changed.entries) {
      await _delegate(() => n.updateSetting(entry.key, entry.value),
          platformSettingsNotifierProvider);
    }
    _ref.invalidate(platformSettingsProvider);
    _ref.invalidate(adminAuditProvider);
  }
}

final adminActionsProvider = Provider<AdminActions>((ref) => AdminActions(ref));
