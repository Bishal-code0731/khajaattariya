import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/supabase/supabase_rider_repository.dart';
import '../domain/models/rider_model.dart';
import '../domain/models/rider_earning_model.dart';
import '../domain/repositories/rider_repository.dart';

part 'rider_provider.g.dart';

final riderRepositoryProvider =
    Provider<RiderRepository>((ref) => const SupabaseRiderRepository());

@Riverpod(keepAlive: true)
Future<RiderModel?> riderProfile(Ref ref, String riderId) =>
    ref.watch(riderRepositoryProvider).fetchProfile(riderId);

@Riverpod(keepAlive: true)
class RiderOnlineNotifier extends _$RiderOnlineNotifier {
  @override
  AsyncValue<bool> build() => const AsyncValue.data(false);

  Future<void> loadStatus(String riderId) async {
    try {
      final isOnline =
          await ref.read(riderRepositoryProvider).fetchOnlineStatus(riderId);
      state = AsyncValue.data(isOnline);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Flips online/offline.
  Future<Object?> toggle(String riderId) async {
    if (state.isLoading) return null;
    final current = state.valueOrNull ?? false;
    state = const AsyncValue<bool>.loading()
        .copyWithPrevious(AsyncValue.data(current));
    try {
      await ref.read(riderRepositoryProvider).setOnline(riderId, !current);
      state = AsyncValue.data(!current);
      return null;
    } catch (e) {
      state = AsyncValue.data(current);
      return e;
    }
  }
}

@Riverpod(keepAlive: true)
Future<List<RiderEarningModel>> riderEarnings(Ref ref, String riderId) =>
    ref.watch(riderRepositoryProvider).fetchEarnings(riderId);

@Riverpod(keepAlive: true)
Future<Map<String, double>> riderEarningsSummary(Ref ref, String riderId) =>
    ref.watch(riderRepositoryProvider).fetchEarningsSummary(riderId);

@Riverpod(keepAlive: true)
Future<List<RiderModel>> allRiders(Ref ref) =>
    ref.watch(riderRepositoryProvider).fetchAllRiders();

@Riverpod(keepAlive: true)
class RiderApprovalNotifier extends _$RiderApprovalNotifier {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> approveRider(String riderId) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(riderRepositoryProvider).approve(riderId);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> rejectRider(String riderId, String note) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(riderRepositoryProvider).reject(riderId, note);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
class RiderRegistration extends _$RiderRegistration {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> register({
    required String riderId,
    required String vehicleType,
    String? vehicleNumber,
  }) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(riderRepositoryProvider).register(
            riderId: riderId,
            vehicleType: vehicleType,
            vehicleNumber: vehicleNumber,
          );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
