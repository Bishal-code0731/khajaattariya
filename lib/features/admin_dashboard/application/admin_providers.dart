import '../../../core/errors/user_message.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/supabase/supabase_admin_repository.dart';
import '../domain/repositories/admin_repository.dart';

part 'admin_providers.g.dart';

final adminRepositoryProvider =
    Provider<AdminRepository>((ref) => SupabaseAdminRepository());

@Riverpod(keepAlive: true)
class RestaurantApprovalNotifier extends _$RestaurantApprovalNotifier {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> approve(String restaurantId) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(adminRepositoryProvider);
      if (!await repo.approveRestaurant(restaurantId)) {
        throw const AppError(AppErrorKind.generic);
      }
      await repo.insertAuditLog(
        actorId: repo.currentUserId,
        action: 'approve_restaurant',
        targetTable: 'restaurants',
        targetId: restaurantId,
        data: {'is_approved': true},
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> reject(String restaurantId, String note) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(adminRepositoryProvider);
      if (!await repo.rejectRestaurant(restaurantId, note)) {
        throw const AppError(AppErrorKind.generic);
      }
      await repo.insertAuditLog(
        actorId: repo.currentUserId,
        action: 'reject_restaurant',
        targetTable: 'restaurants',
        targetId: restaurantId,
        data: {'is_approved': false, 'note': note},
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
Future<List<Map<String, dynamic>>> pendingRestaurants(Ref ref) =>
    ref.watch(adminRepositoryProvider).fetchPendingRestaurants();

@Riverpod(keepAlive: true)
Future<List<Map<String, dynamic>>> auditLogs(Ref ref) =>
    ref.watch(adminRepositoryProvider).fetchAuditLogs();

@Riverpod(keepAlive: true)
class PlatformSettingsNotifier extends _$PlatformSettingsNotifier {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> updateSetting(String key, String value) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(adminRepositoryProvider);
      await repo.upsertSetting(key, value, updatedBy: repo.currentUserId);
      await repo.insertAuditLog(
        actorId: repo.currentUserId,
        action: 'update_setting',
        targetTable: 'platform_settings',
        targetId: key,
        data: {'value': value},
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
