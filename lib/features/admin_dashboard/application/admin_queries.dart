import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/admin_models.dart';
import '../domain/repositories/admin_repository.dart';
import 'admin_providers.dart';

AdminRepository _repo(Ref ref) => ref.watch(adminRepositoryProvider);

final adminUsersProvider =
    FutureProvider.family<List<AdminUser>, AdminUserQuery>(
        (ref, query) => _repo(ref).fetchUsers(query));

final adminUserCountsProvider =
    FutureProvider<AdminUserCounts?>((ref) => _repo(ref).fetchUserCounts());

final adminRestaurantsProvider = FutureProvider<List<AdminRestaurant>>(
    (ref) => _repo(ref).fetchRestaurants());

final adminOrdersProvider =
    FutureProvider<List<AdminOrder>>((ref) => _repo(ref).fetchOrders());

final adminCouponsProvider =
    FutureProvider<List<AdminCoupon>>((ref) => _repo(ref).fetchCoupons());

final adminRefundsProvider =
    FutureProvider<List<AdminRefund>>((ref) => _repo(ref).fetchRefunds());

final adminSettlementsProvider = FutureProvider<List<AdminSettlement>>(
    (ref) => _repo(ref).fetchSettlements());

final adminRiderCashProvider =
    FutureProvider<Map<String, double>>((ref) => _repo(ref).fetchRiderCash());

final adminAuditProvider =
    FutureProvider<List<AdminAuditEntry>>((ref) => _repo(ref).fetchAudit());

final adminOverviewProvider =
    FutureProvider<AdminOverview>((ref) => _repo(ref).fetchOverview());
