import '../models/category_model.dart';
import '../models/day_part.dart';
import '../models/food_item_model.dart';
import '../models/restaurant_model.dart';

abstract class RestaurantRepository {
  /// Paginated — [page] is 0-indexed.
  Future<List<RestaurantModel>> getRestaurants(
      {int page = 0, int pageSize = 20});
  Future<List<RestaurantModel>> getFeaturedRestaurants();
  Future<List<FoodItemModel>> getMenuItems(String restaurantId);
  Future<List<FoodItemModel>> getPopularItems();
  Future<List<FoodItemModel>> getFoodsByCategory(String categoryId);

  /// Dishes of open restaurants that cost at most [price], dearest first.
  Future<List<FoodItemModel>> getDishesUpTo(int price);

  /// Dishes of open restaurants that suit [part] of the day.
  Future<List<FoodItemModel>> getDishesFor(DayPart part);
  Future<List<CategoryModel>> getCategories();
  Future<RestaurantModel?> getRestaurantById(String id);
  Future<List<Map<String, dynamic>>> getActiveBanners();
}
