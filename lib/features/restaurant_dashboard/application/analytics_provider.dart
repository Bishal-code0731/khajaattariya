import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/cache/memory_cache.dart';
import '../data/supabase/supabase_restaurant_analytics_repository.dart';
import '../domain/models/restaurant_analytics.dart';
import '../domain/repositories/restaurant_analytics_repository.dart';

export '../domain/models/restaurant_analytics.dart';

final restaurantAnalyticsRepositoryProvider =
    Provider<RestaurantAnalyticsRepository>(
  (ref) => const SupabaseRestaurantAnalyticsRepository(),
);

final restaurantDailySalesProvider =
    FutureProvider.family<List<DailySales>, String>((ref, restaurantId) {
  final since = DateTime.now().subtract(const Duration(days: 6));
  return ref
      .watch(restaurantAnalyticsRepositoryProvider)
      .fetchDailySales(restaurantId, since);
});

final restaurantMonthlySalesProvider =
    FutureProvider.family<List<DailySales>, String>((ref, restaurantId) {
  final since = DateTime.now().subtract(const Duration(days: 29));
  return ref
      .watch(restaurantAnalyticsRepositoryProvider)
      .fetchDailySales(restaurantId, since);
});

/// Clears cached analytics so pull-to-refresh really reloads.
void refreshRestaurantAnalytics(WidgetRef ref, String restaurantId) {
  MemoryCache.instance.invalidate('analytics_summary:$restaurantId');
  ref.invalidate(restaurantMonthlySalesProvider(restaurantId));
  ref.invalidate(restaurantAnalyticsSummaryProvider(restaurantId));
  ref.invalidate(restaurantDailySalesProvider(restaurantId));
}

final restaurantAnalyticsSummaryProvider =
    FutureProvider.family<RestaurantAnalyticsSummary, String>(
        (ref, restaurantId) async {
  final repository = ref.watch(restaurantAnalyticsRepositoryProvider);
  return MemoryCache.instance.fetch('analytics_summary:$restaurantId',
      () => repository.fetchSummary(restaurantId),
      ttl: const Duration(minutes: 5));
});
