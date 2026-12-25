import '../../../core/enums/user_role.dart';
import '../../../core/router/route_names.dart';

String routeForPush(Map<String, dynamic> data, UserRole role) {
  final type = data['type'] as String? ?? '';
  final orderId = (data['order_id'] as String?)?.trim();
  final hasOrder = orderId != null && orderId.isNotEmpty;

  if (role == UserRole.restaurant && type == 'new_order') {
    return RouteNames.restaurantDashboard;
  }
  if (role == UserRole.rider && type == 'delivery_available') {
    return RouteNames.riderDashboard;
  }
  if (hasOrder) return '${RouteNames.orderDetail}/$orderId';

  return switch (type) {
    'approval' || 'payout' || 'cash' || 'account' => role.homeRoute,
    _ => RouteNames.notifications,
  };
}
