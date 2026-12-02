import 'payout_models.dart';

abstract class PayoutsRepository {
  Future<PayoutSummary> restaurantSummary(String restaurantId);

  Future<List<RestaurantPayout>> payouts({String? restaurantId});

  Future<List<UnsettledRestaurant>> unsettledRestaurants();
  Future<List<UnpaidRider>> unpaidRiders();

  Future<void> createRestaurantPayout(String restaurantId);
  Future<void> markRestaurantPayoutPaid(String payoutId, String? reference);
  Future<void> payRider(String riderId, String? reference);
}
