import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/cache/keep_stream.dart';
import '../../../core/network/connectivity_provider.dart';
import '../../../core/network/retry_queue.dart';
import '../data/supabase/supabase_favorites_repository.dart';
import '../domain/models/favorite_model.dart';
import '../domain/repositories/favorites_repository.dart';

part 'favorites_provider.g.dart';

const favoriteToggleRequestType = 'favorite_toggle';

final favoritesRepositoryProvider =
    Provider<FavoritesRepository>((ref) => SupabaseFavoritesRepository());

Future<void> performFavoriteToggle(
  Map<String, dynamic> payload, {
  FavoritesRepository? repository,
}) {
  return (repository ?? SupabaseFavoritesRepository()).toggleFavorite(
    userId: payload['userId'] as String,
    restaurantId: payload['restaurantId'] as String,
  );
}

@riverpod
Stream<List<FavoriteModel>> favorites(Ref ref, String userId) {
  return ref.keepStream(
      ref.watch(favoritesRepositoryProvider).watchFavorites(userId));
}

// Whether a specific restaurant is favorited
@riverpod
Future<bool> isFavorite(
    Ref ref, ({String userId, String restaurantId}) args) async {
  return ref.watch(favoritesRepositoryProvider).isFavorite(
        userId: args.userId,
        restaurantId: args.restaurantId,
      );
}

@riverpod
class FavoriteToggle extends _$FavoriteToggle {
  @override
  AsyncValue<void> build(String restaurantId) => const AsyncValue.data(null);

  Future<void> toggle({
    required String userId,
    required String restaurantId,
  }) async {
    if (state.isLoading) return;

    final payload = {'userId': userId, 'restaurantId': restaurantId};

    if (!await checkIsOnline()) {
      await RetryQueue.instance.enqueue(favoriteToggleRequestType, payload);
      state = AsyncValue.error(
        Exception("You're offline — this will sync once you're back online."),
        StackTrace.current,
      );
      return;
    }

    state = const AsyncValue.loading();
    try {
      await performFavoriteToggle(
        payload,
        repository: ref.read(favoritesRepositoryProvider),
      );
      ref.invalidate(
          isFavoriteProvider((userId: userId, restaurantId: restaurantId)));
      ref.invalidate(favoritesProvider(userId));
      state = const AsyncValue.data(null);
    } catch (e) {
      // The connectivity check passed but the request still failed (e.g.
      await RetryQueue.instance.enqueue(favoriteToggleRequestType, payload);
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}
