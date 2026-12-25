import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/favorite_model.dart';
import '../../domain/repositories/favorites_repository.dart';

class SupabaseFavoritesRepository implements FavoritesRepository {
  @override
  Future<void> toggleFavorite({
    required String userId,
    required String restaurantId,
  }) async {
    final existing = await supabase
        .from('favorites')
        .select('id')
        .eq('user_id', userId)
        .eq('restaurant_id', restaurantId)
        .maybeSingle();

    if (existing != null) {
      await supabase
          .from('favorites')
          .delete()
          .eq('id', existing['id'] as String);
    } else {
      await supabase.from('favorites').insert({
        'user_id': userId,
        'restaurant_id': restaurantId,
      });
    }
  }

  @override
  Stream<List<FavoriteModel>> watchFavorites(String userId) {
    return supabase
        .from('favorites')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .asyncMap((data) async {
          if (data.isEmpty) return const <FavoriteModel>[];

          final restaurantIds =
              data.map((m) => m['restaurant_id'] as String).toSet().toList();
          final restaurantRows = await supabase
              .from('restaurants')
              .select(
                  'id, name, image_url, cuisine_type, rating, delivery_time_min')
              .inFilter('id', restaurantIds);
          final restaurantById = {
            for (final r in restaurantRows) r['id'] as String: r,
          };

          return data
              .map((map) => FavoriteModel.fromMap({
                    ...map,
                    'restaurants': restaurantById[map['restaurant_id']] ?? {},
                  }))
              .toList();
        });
  }

  @override
  Future<bool> isFavorite({
    required String userId,
    required String restaurantId,
  }) async {
    final data = await supabase
        .from('favorites')
        .select('id')
        .eq('user_id', userId)
        .eq('restaurant_id', restaurantId)
        .maybeSingle();
    return data != null;
  }
}
