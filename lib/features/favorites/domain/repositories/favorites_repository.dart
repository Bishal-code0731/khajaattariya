import '../models/favorite_model.dart';

abstract interface class FavoritesRepository {
  Future<void> toggleFavorite({
    required String userId,
    required String restaurantId,
  });

  Stream<List<FavoriteModel>> watchFavorites(String userId);

  Future<bool> isFavorite({
    required String userId,
    required String restaurantId,
  });
}
