import '../../../../core/backend/supabase/supabase_client.dart';
import '../../../../core/backend/supabase/supabase_error_mapper.dart';
import '../../domain/models/restaurant_analytics.dart';
import '../../domain/repositories/restaurant_analytics_repository.dart';

class SupabaseRestaurantAnalyticsRepository
    implements RestaurantAnalyticsRepository {
  const SupabaseRestaurantAnalyticsRepository();

  @override
  Future<List<DailySales>> fetchDailySales(
      String restaurantId, DateTime since) async {
    final data = await supabase
        .from('daily_sales')
        .select('date, total_orders, total_revenue')
        .eq('restaurant_id', restaurantId)
        .gte('date', since.toIso8601String().split('T').first)
        .order('date', ascending: true);
    return (data as List)
        .map((m) => DailySales.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<RestaurantAnalyticsSummary> fetchSummary(String restaurantId) async {
    try {
      final data = await supabase.rpc('restaurant_analytics_summary',
          params: {'p_restaurant_id': restaurantId});
      return RestaurantAnalyticsSummary.fromServer(
          Map<String, dynamic>.from(data as Map));
    } catch (e) {
      if (!isMissingBackendFunction(e)) rethrow;
    }
    final since = DateTime.now().subtract(const Duration(days: 30));
    final orders = await supabase
        .from('orders')
        .select('id, status, customer_id, created_at')
        .eq('restaurant_id', restaurantId)
        .gte('created_at', since.toIso8601String());

    final orderRows = (orders as List).cast<Map<String, dynamic>>();
    if (orderRows.isEmpty) return RestaurantAnalyticsSummary.empty;

    final totalOrders = orderRows.length;
    final completed = orderRows.where((o) => o['status'] == 'delivered').length;
    final cancelled = orderRows.where((o) => o['status'] == 'cancelled').length;

    final customerCounts = <String, int>{};
    final ordersByHour = <int, int>{};
    for (final o in orderRows) {
      final customerId = o['customer_id'] as String?;
      if (customerId != null) {
        customerCounts[customerId] = (customerCounts[customerId] ?? 0) + 1;
      }
      final createdAt = DateTime.tryParse(o['created_at'] as String? ?? '');
      if (createdAt != null) {
        final hour = createdAt.toLocal().hour;
        ordersByHour[hour] = (ordersByHour[hour] ?? 0) + 1;
      }
    }
    final uniqueCustomers = customerCounts.length;
    final repeatCustomers = customerCounts.values.where((c) => c > 1).length;

    final orderIds = orderRows
        .where((o) => o['status'] == 'delivered')
        .map((o) => o['id'] as String)
        .toList();
    final items = orderIds.isEmpty
        ? const []
        : await supabase
            .from('order_items')
            .select('name, quantity, subtotal')
            .inFilter('order_id', orderIds);

    final byFood = <String, TopFoodItem>{};
    for (final row in items.cast<Map<String, dynamic>>()) {
      final name = row['name'] as String? ?? '-';
      final qty = (row['quantity'] as num?)?.toInt() ?? 0;
      final subtotal = (row['subtotal'] as num?)?.toDouble() ?? 0;
      final existing = byFood[name];
      byFood[name] = TopFoodItem(
        name: name,
        quantitySold: (existing?.quantitySold ?? 0) + qty,
        revenue: (existing?.revenue ?? 0) + subtotal,
      );
    }
    final topFoods = byFood.values.toList()
      ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));

    return RestaurantAnalyticsSummary(
      totalOrders: totalOrders,
      completedOrders: completed,
      cancelledOrders: cancelled,
      cancellationRate: totalOrders == 0 ? 0 : cancelled / totalOrders,
      uniqueCustomers: uniqueCustomers,
      repeatCustomers: repeatCustomers,
      topFoods: topFoods.take(5).toList(),
      ordersByHour: ordersByHour,
    );
  }
}
