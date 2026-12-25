import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/cache/offline_first_list_notifier.dart';
import '../data/supabase/restaurant_repository_impl.dart';
import '../domain/models/day_part.dart';
import '../domain/models/food_item_model.dart';
import '../domain/models/restaurant_model.dart';
import 'restaurant_provider.dart';

/// Amounts in the money filter on Home.
const dishAmounts = [100, 150, 250, 500];

final homeClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

typedef _Dishes = OfflineFirstListNotifier<FoodItemModel>;

/// Dishes of open restaurants that cost at most this much, dearest first.
final dishesUpToProvider = StateNotifierProvider.autoDispose
    .family<_Dishes, AsyncValue<List<FoodItemModel>>, int>((ref, price) {
  final repo = ref.watch(restaurantRepositoryProvider);
  return OfflineFirstListNotifier(
    diskKey: RestaurantRepositoryImpl.upToDiskKey(price),
    fromMap: FoodItemModel.fromMap,
    fetch: () => repo.getDishesUpTo(price),
  );
});

/// Dishes of open restaurants that suit this part of the day.
final dayPartDishesProvider = StateNotifierProvider.autoDispose
    .family<_Dishes, AsyncValue<List<FoodItemModel>>, DayPart>((ref, part) {
  final repo = ref.watch(restaurantRepositoryProvider);
  return OfflineFirstListNotifier(
    diskKey: RestaurantRepositoryImpl.dayPartDiskKey(part),
    fromMap: FoodItemModel.fromMap,
    fetch: () => repo.getDishesFor(part),
  );
});

/// Open restaurants people rate best. A few reviews count less than many.
List<RestaurantModel> popularRestaurants(List<RestaurantModel> all) {
  double score(RestaurantModel r) =>
      (r.rating * r.reviewCount + 3.5 * 5) / (r.reviewCount + 5);
  return (all.where((r) => r.isOpen && r.reviewCount > 0).toList()
        ..sort((a, b) => score(b).compareTo(score(a))))
      .take(6)
      .toList();
}

/// Takes one dish of each restaurant in turn, so no restaurant fills the row.
List<FoodItemModel> mixRestaurants(List<FoodItemModel> dishes,
    {int count = 10}) {
  final turns = <String, int>{};
  final ranked = [
    for (final (i, d) in dishes.indexed)
      (d, turns.update(d.restaurantId, (n) => n + 1, ifAbsent: () => 0), i),
  ]..sort((a, b) => a.$2 != b.$2 ? a.$2 - b.$2 : a.$3 - b.$3);
  return [for (final (dish, _, _) in ranked.take(count)) dish];
}
