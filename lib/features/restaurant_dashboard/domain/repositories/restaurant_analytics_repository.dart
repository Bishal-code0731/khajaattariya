import '../models/restaurant_analytics.dart';

abstract class RestaurantAnalyticsRepository {
  Future<List<DailySales>> fetchDailySales(String restaurantId, DateTime since);

  Future<RestaurantAnalyticsSummary> fetchSummary(String restaurantId);
}
