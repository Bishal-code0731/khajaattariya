import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/supabase/supabase_restaurant_hours_repository.dart';
import '../domain/models/restaurant_hours_model.dart';
import '../domain/repositories/restaurant_hours_repository.dart';

part 'restaurant_hours_provider.g.dart';

final restaurantHoursRepositoryProvider = Provider<RestaurantHoursRepository>(
    (ref) => SupabaseRestaurantHoursRepository());

@Riverpod(keepAlive: true)
Future<List<RestaurantHoursModel>> restaurantHours(
    Ref ref, String restaurantId) {
  return ref.watch(restaurantHoursRepositoryProvider).fetchHours(restaurantId);
}

@Riverpod(keepAlive: true)
class RestaurantHoursNotifier extends _$RestaurantHoursNotifier {
  @override
  AsyncValue<void> build(String restaurantId) => const AsyncValue.data(null);

  Future<bool> saveHours(List<RestaurantHoursModel> hours) async {
    state = const AsyncValue.loading();
    try {
      await ref
          .read(restaurantHoursRepositoryProvider)
          .saveHours(restaurantId, hours);
      ref.invalidate(restaurantHoursProvider(restaurantId));
      state = const AsyncValue.data(null);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }
}

/// Initializes 7 default rows if none exist
Future<void> initRestaurantHours(String restaurantId) =>
    SupabaseRestaurantHoursRepository().initDefaultHours(restaurantId);
