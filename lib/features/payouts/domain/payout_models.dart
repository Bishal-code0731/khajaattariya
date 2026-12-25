double _d(Object? v) => v is num ? v.toDouble() : (double.tryParse('$v') ?? 0);
int _i(Object? v) => v is num ? v.toInt() : (int.tryParse('$v') ?? 0);
DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

class PayoutSummary {
  const PayoutSummary({
    required this.ordersCount,
    required this.grossSales,
    required this.commission,
    required this.netAmount,
  });

  final int ordersCount;
  final double grossSales;
  final double commission;
  final double netAmount;

  static const empty =
      PayoutSummary(ordersCount: 0, grossSales: 0, commission: 0, netAmount: 0);

  factory PayoutSummary.fromMap(Map<String, dynamic> m) => PayoutSummary(
        ordersCount: _i(m['orders_count']),
        grossSales: _d(m['gross_sales']),
        commission: _d(m['commission']),
        netAmount: _d(m['net_amount']),
      );
}

class RestaurantPayout {
  const RestaurantPayout({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.ordersCount,
    required this.grossSales,
    required this.commission,
    required this.netAmount,
    required this.isPaid,
    required this.createdAt,
    this.reference,
    this.paidAt,
  });

  final String id;
  final String restaurantId;
  final String? restaurantName;
  final int ordersCount;
  final double grossSales;
  final double commission;
  final double netAmount;
  final bool isPaid;
  final String? reference;
  final DateTime createdAt;
  final DateTime? paidAt;

  factory RestaurantPayout.fromMap(Map<String, dynamic> m) {
    final restaurant = m['restaurants'];
    return RestaurantPayout(
      id: m['id'] as String,
      restaurantId: m['restaurant_id'] as String,
      restaurantName: restaurant is Map ? restaurant['name'] as String? : null,
      ordersCount: _i(m['orders_count']),
      grossSales: _d(m['gross_sales']),
      commission: _d(m['commission']),
      netAmount: _d(m['net_amount']),
      isPaid: m['status'] == 'paid',
      reference: m['reference'] as String?,
      createdAt: _date(m['created_at']) ?? DateTime.now(),
      paidAt: _date(m['paid_at']),
    );
  }
}

class UnsettledRestaurant {
  const UnsettledRestaurant({
    required this.restaurantId,
    required this.name,
    required this.summary,
  });

  final String restaurantId;
  final String name;
  final PayoutSummary summary;

  factory UnsettledRestaurant.fromMap(Map<String, dynamic> m) =>
      UnsettledRestaurant(
        restaurantId: m['restaurant_id'] as String,
        name: m['restaurant_name'] as String? ?? '',
        summary: PayoutSummary.fromMap(m),
      );
}

class UnpaidRider {
  const UnpaidRider({
    required this.riderId,
    required this.name,
    required this.phone,
    required this.deliveries,
    required this.amount,
  });

  final String riderId;
  final String name;
  final String? phone;
  final int deliveries;
  final double amount;

  factory UnpaidRider.fromMap(Map<String, dynamic> m) => UnpaidRider(
        riderId: m['rider_id'] as String,
        name: m['rider_name'] as String? ?? '',
        phone: m['phone'] as String?,
        deliveries: _i(m['deliveries']),
        amount: _d(m['amount']),
      );
}
