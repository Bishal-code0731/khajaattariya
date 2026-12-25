import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/supabase/supabase_owner_restaurant_repository.dart';
import '../domain/models/owner_restaurant.dart';
import '../domain/repositories/owner_restaurant_repository.dart';

final ownerRestaurantRepositoryProvider = Provider<OwnerRestaurantRepository>(
  (ref) => const SupabaseOwnerRestaurantRepository(),
);

final ownerRestaurantProvider =
    FutureProvider.autoDispose.family<OwnerRestaurant?, String>((ref, ownerId) {
  return ref.watch(ownerRestaurantRepositoryProvider).fetchForOwner(ownerId);
});

class OwnerRestaurantActions {
  const OwnerRestaurantActions(this._repository);

  final OwnerRestaurantRepository _repository;

  Future<void> setOpen(String restaurantId, bool isOpen) =>
      _repository.setOpen(restaurantId, isOpen);

  Future<void> setBusy(String restaurantId, int extraMinutes) =>
      _repository.setBusy(restaurantId, extraMinutes);

  Future<void> setOffer(String restaurantId, String? offer) =>
      _repository.setOffer(restaurantId, offer);

  Future<void> updateDetails(
          String restaurantId, RestaurantDetailsInput input) =>
      _repository.updateDetails(restaurantId, input);
}

final ownerRestaurantActionsProvider = Provider<OwnerRestaurantActions>(
  (ref) => OwnerRestaurantActions(ref.watch(ownerRestaurantRepositoryProvider)),
);
