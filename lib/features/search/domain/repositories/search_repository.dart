import '../../../home/domain/models/food_item_model.dart';
import '../../../home/domain/models/restaurant_model.dart';

abstract interface class SearchRepository {
  Future<List<RestaurantModel>> searchRestaurants(String query);

  Future<List<FoodItemModel>> searchFoodItems(String query);
}
