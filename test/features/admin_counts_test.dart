import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/backend/supabase/supabase_error_mapper.dart';
import 'package:khaja_attariya/features/admin_dashboard/domain/admin_models.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/application/analytics_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

void main() {
  test('overview reads the server counts', () {
    final o = AdminOverview.fromServer({
      'orders_today': 12,
      'delivered_today': 9,
      'delivered_value_today': 2450.5,
      'active_restaurants': 3,
      'pending_restaurants': 1,
      'pending_riders': 2,
      'open_tickets': 4,
      'pending_refunds': 0,
      'pending_settlements': 1,
      'pending_settlement_amount': 300,
    });
    expect(o.ordersToday, 12);
    expect(o.deliveredValueToday, 2450.5);
    expect(o.pendingApprovals, 3);
    expect(o.pendingSettlementAmount, 300);
  });

  test('user counts by role', () {
    final c = AdminUserCounts.fromServer(
        {'total': 7, 'customer': 2, 'restaurant': 2, 'rider': 1, 'admin': 2});
    expect(c.total, 7);
    expect(c.of('restaurant'), 2);
    expect(c.of('unknown'), 0);
  });

  test('search text cannot break the server filter', () {
    expect(adminUserSearchPattern('  Sita  '), 'Sita');
    expect(adminUserSearchPattern('a,b(c)%_*'), 'a b c');
    expect(adminUserSearchPattern('98-1234'), '98-1234');
  });

  test('restaurant analytics read the server summary', () {
    final s = RestaurantAnalyticsSummary.fromServer({
      'total_orders': 10,
      'completed_orders': 7,
      'cancelled_orders': 2,
      'unique_customers': 5,
      'repeat_customers': 3,
      'orders_by_hour': {'12': 4, '19': 6},
      'top_foods': [
        {'name': 'Momo', 'quantity': 14, 'revenue': 2100},
        {'name': 'Tea', 'quantity': 6, 'revenue': 240},
      ],
    });
    expect(s.cancellationRate, closeTo(0.2, 1e-9));
    expect(s.ordersByHour[19], 6);
    expect(s.topFoods.first.name, 'Momo');
    expect(s.topFoods.first.quantitySold, 14);
  });

  test('a server without the new function is detected', () {
    expect(
        isMissingBackendFunction(const PostgrestException(
            message: 'Could not find the function public.admin_overview',
            code: 'PGRST202')),
        isTrue);
    expect(
        isMissingBackendFunction(
            const PostgrestException(message: 'denied', code: '42501')),
        isFalse);
    expect(isMissingBackendFunction(Exception('offline')), isFalse);
  });
}
