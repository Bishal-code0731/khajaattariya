import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/enums/user_role.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/features/notifications/application/push_routing.dart';

void main() {
  const order = 'a1b2c3d4-0000-0000-0000-000000000000';

  test('order updates open the order for customers', () {
    expect(
        routeForPush(
            {'type': 'order_status', 'order_id': order}, UserRole.customer),
        '${RouteNames.orderDetail}/$order');
  });

  test('a new order takes the restaurant to its kitchen board', () {
    expect(
        routeForPush(
            {'type': 'new_order', 'order_id': order}, UserRole.restaurant),
        RouteNames.restaurantDashboard);
  });

  test('an available delivery takes the rider to the dashboard', () {
    expect(
        routeForPush(
            {'type': 'delivery_available', 'order_id': order}, UserRole.rider),
        RouteNames.riderDashboard);
  });

  test('other order events for restaurants and riders open the order', () {
    expect(
        routeForPush(
            {'type': 'order_status', 'order_id': order}, UserRole.rider),
        '${RouteNames.orderDetail}/$order');
    expect(
        routeForPush(
            {'type': 'order_status', 'order_id': order}, UserRole.restaurant),
        '${RouteNames.orderDetail}/$order');
  });

  test('refunds open the order', () {
    expect(
        routeForPush({'type': 'refund', 'order_id': order}, UserRole.customer),
        '${RouteNames.orderDetail}/$order');
  });

  test('account, payout, cash and approval go to the role home', () {
    expect(routeForPush({'type': 'payout'}, UserRole.restaurant),
        RouteNames.restaurantDashboard);
    expect(routeForPush({'type': 'cash'}, UserRole.rider),
        RouteNames.riderDashboard);
    expect(routeForPush({'type': 'account'}, UserRole.rider),
        RouteNames.riderDashboard);
    expect(routeForPush({'type': 'approval'}, UserRole.admin),
        RouteNames.adminDashboard);
  });

  test('anything else, or a blank order id, opens the notification list', () {
    expect(routeForPush({'type': 'system'}, UserRole.customer),
        RouteNames.notifications);
    expect(
        routeForPush(
            {'type': 'order_status', 'order_id': ' '}, UserRole.customer),
        RouteNames.notifications);
    expect(routeForPush(const {}, UserRole.customer), RouteNames.notifications);
  });
}
