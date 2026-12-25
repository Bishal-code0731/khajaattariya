import '../models/restaurant_hours_model.dart';

abstract interface class RestaurantHoursRepository {
  Future<List<RestaurantHoursModel>> fetchHours(String restaurantId);

  Future<void> saveHours(String restaurantId, List<RestaurantHoursModel> hours);

  Future<void> initDefaultHours(String restaurantId);
}
