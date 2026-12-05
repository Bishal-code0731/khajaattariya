import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/supabase/supabase_rating_repository.dart';
import '../domain/models/rating_model.dart';
import '../domain/repositories/rating_repository.dart';

part 'rating_provider.g.dart';

final ratingRepositoryProvider =
    Provider<RatingRepository>((ref) => SupabaseRatingRepository());

@Riverpod(keepAlive: true)
Future<List<RatingModel>> restaurantRatings(
    Ref ref, String restaurantId, int limit) {
  return ref
      .watch(ratingRepositoryProvider)
      .restaurantRatings(restaurantId, limit);
}

@Riverpod(keepAlive: true)
class RatingNotifier extends _$RatingNotifier {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> submitRating({
    required String orderId,
    required String customerId,
    required String restaurantId,
    required int rating,
    String? review,
  }) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(ratingRepositoryProvider).submitRating(
            orderId: orderId,
            customerId: customerId,
            restaurantId: restaurantId,
            rating: rating,
            review: review,
          );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}
