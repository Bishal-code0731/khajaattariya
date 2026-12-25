import '../models/owner_restaurant.dart';

abstract class OwnerRestaurantRepository {
  Future<OwnerRestaurant?> fetchForOwner(String ownerId);

  Future<void> setOpen(String restaurantId, bool isOpen);

  Future<void> setBusy(String restaurantId, int extraMinutes);

  Future<void> setOffer(String restaurantId, String? offer);

  Future<void> updateDetails(String restaurantId, RestaurantDetailsInput input);

  Future<void> register({
    required String ownerId,
    required String name,
    required String cuisineType,
    String? address,
    String? phone,
    String? imageUrl,
    required int deliveryTimeMin,
    required double deliveryFee,
    double? latitude,
    double? longitude,
  });
}
