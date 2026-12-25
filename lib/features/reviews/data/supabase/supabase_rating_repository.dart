import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/rating_model.dart';
import '../../domain/repositories/rating_repository.dart';

class SupabaseRatingRepository implements RatingRepository {
  @override
  Future<List<RatingModel>> restaurantRatings(
      String restaurantId, int limit) async {
    final data = await supabase
        .from('ratings')
        .select()
        .eq('restaurant_id', restaurantId)
        .order('created_at', ascending: false)
        .limit(limit);
    return (data as List)
        .map((m) => RatingModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> submitRating({
    required String orderId,
    required String customerId,
    required String restaurantId,
    required int rating,
    String? review,
  }) async {
    await supabase.from('ratings').insert({
      'order_id': orderId,
      'customer_id': customerId,
      'restaurant_id': restaurantId,
      'rating': rating,
      'review': review,
    });
  }
}
