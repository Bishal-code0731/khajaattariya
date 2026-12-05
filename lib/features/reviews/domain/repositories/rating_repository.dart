import '../models/rating_model.dart';

abstract interface class RatingRepository {
  Future<List<RatingModel>> restaurantRatings(String restaurantId, int limit);

  Future<void> submitRating({
    required String orderId,
    required String customerId,
    required String restaurantId,
    required int rating,
    String? review,
  });
}
