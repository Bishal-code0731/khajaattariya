import '../../../../core/backend/supabase/supabase_client.dart';
import '../../../home/data/supabase/restaurant_repository_impl.dart';
import '../../../home/domain/models/food_item_model.dart';
import '../../../home/domain/models/restaurant_model.dart';
import '../../domain/repositories/search_repository.dart';

class SupabaseSearchRepository implements SearchRepository {
  @override
  Future<List<RestaurantModel>> searchRestaurants(String query) async {
    final rows = await supabase
        .from('restaurants')
        .select()
        .eq('is_active', true)
        .ilike('name', '%$query%')
        .order('rating', ascending: false)
        .limit(10);
    return rows.map((m) => RestaurantModel.fromMap(m)).toList();
  }

  @override
  Future<List<FoodItemModel>> searchFoodItems(String query) async {
    final rows = await supabase
        .from('menu_items')
        .select(menuItemSelect)
        .eq('is_available', true)
        .ilike('name', '%$query%')
        .limit(15);
    return rows.map((m) => FoodItemModel.fromMap(m)).toList();
  }
}
