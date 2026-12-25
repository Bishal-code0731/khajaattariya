class DailySales {
  final DateTime date;
  final int totalOrders;
  final double totalRevenue;

  const DailySales({
    required this.date,
    required this.totalOrders,
    required this.totalRevenue,
  });

  factory DailySales.fromMap(Map<String, dynamic> map) {
    return DailySales(
      date: DateTime.parse(map['date'] as String),
      totalOrders: map['total_orders'] as int,
      totalRevenue: (map['total_revenue'] as num).toDouble(),
    );
  }
}

class SalesKpis {
  const SalesKpis({
    required this.todayRevenue,
    required this.todayOrders,
    required this.weekRevenue,
    required this.weekOrders,
    required this.monthRevenue,
    required this.monthOrders,
  });

  final double todayRevenue;
  final int todayOrders;
  final double weekRevenue;
  final int weekOrders;
  final double monthRevenue;
  final int monthOrders;

  double get averageOrderValue =>
      monthOrders == 0 ? 0 : monthRevenue / monthOrders;

  factory SalesKpis.fromDaily(List<DailySales> monthly, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final startOfWeek = startOfToday.subtract(const Duration(days: 6));
    var tRev = 0.0, wRev = 0.0, mRev = 0.0;
    var tOrd = 0, wOrd = 0, mOrd = 0;
    for (final d in monthly) {
      final day = DateTime(d.date.year, d.date.month, d.date.day);
      mRev += d.totalRevenue;
      mOrd += d.totalOrders;
      if (!day.isBefore(startOfWeek)) {
        wRev += d.totalRevenue;
        wOrd += d.totalOrders;
      }
      if (day == startOfToday) {
        tRev += d.totalRevenue;
        tOrd += d.totalOrders;
      }
    }
    return SalesKpis(
      todayRevenue: tRev,
      todayOrders: tOrd,
      weekRevenue: wRev,
      weekOrders: wOrd,
      monthRevenue: mRev,
      monthOrders: mOrd,
    );
  }
}

class TopFoodItem {
  final String name;
  final int quantitySold;
  final double revenue;
  const TopFoodItem(
      {required this.name, required this.quantitySold, required this.revenue});
}

class RestaurantAnalyticsSummary {
  final int totalOrders;
  final int completedOrders;
  final int cancelledOrders;
  final double cancellationRate; // 0..1
  final int uniqueCustomers;
  final int repeatCustomers;
  final List<TopFoodItem> topFoods;
  final Map<int, int> ordersByHour; // 0..23 -> count, for peak-hours chart

  const RestaurantAnalyticsSummary({
    required this.totalOrders,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.cancellationRate,
    required this.uniqueCustomers,
    required this.repeatCustomers,
    required this.topFoods,
    required this.ordersByHour,
  });

  factory RestaurantAnalyticsSummary.fromServer(Map<String, dynamic> m) {
    int i(Object? v) => (v as num?)?.toInt() ?? 0;
    final total = i(m['total_orders']);
    final cancelled = i(m['cancelled_orders']);
    final hours = Map<String, dynamic>.from(m['orders_by_hour'] as Map? ?? {});
    final foods = (m['top_foods'] as List? ?? const [])
        .map((f) => Map<String, dynamic>.from(f as Map))
        .map((f) => TopFoodItem(
              name: f['name'] as String? ?? '-',
              quantitySold: i(f['quantity']),
              revenue: (f['revenue'] as num?)?.toDouble() ?? 0,
            ))
        .toList();
    return RestaurantAnalyticsSummary(
      totalOrders: total,
      completedOrders: i(m['completed_orders']),
      cancelledOrders: cancelled,
      cancellationRate: total == 0 ? 0 : cancelled / total,
      uniqueCustomers: i(m['unique_customers']),
      repeatCustomers: i(m['repeat_customers']),
      topFoods: foods,
      ordersByHour: {
        for (final e in hours.entries) int.parse(e.key): i(e.value),
      },
    );
  }

  static const empty = RestaurantAnalyticsSummary(
    totalOrders: 0,
    completedOrders: 0,
    cancelledOrders: 0,
    cancellationRate: 0,
    uniqueCustomers: 0,
    repeatCustomers: 0,
    topFoods: [],
    ordersByHour: {},
  );
}
