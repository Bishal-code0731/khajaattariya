import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../admin_dashboard/application/admin_providers.dart';
import '../../admin_dashboard/application/admin_queries.dart';
import '../../cart/application/cart_notifier.dart';
import '../../favorites/application/favorites_provider.dart';
import '../../orders/application/order_provider.dart';
import '../../payments/application/coupon_provider.dart';
import '../../payments/application/payment_provider.dart';
import '../../payments/application/refund_provider.dart';
import '../../rider/application/rider_provider.dart';
import '../../support/application/support_provider.dart';

final List<ProviderOrFamily> sessionScopedProviders = [
  cartNotifierProvider,
  paymentNotifierProvider,
  couponValidationProvider,
  placeOrderProvider,
  orderStreamProvider,
  customerOrdersStreamProvider,
  recentOrdersProvider,
  favoritesProvider,
  allCouponsProvider,
  allRefundsProvider,
  allRidersProvider,
  allTicketsProvider,
  pendingRestaurantsProvider,
  auditLogsProvider,
  adminUsersProvider,
  adminUserCountsProvider,
  adminRestaurantsProvider,
  adminOrdersProvider,
  adminCouponsProvider,
  adminRefundsProvider,
  adminSettlementsProvider,
  adminRiderCashProvider,
  adminAuditProvider,
  adminOverviewProvider,
];

void resetSessionState(void Function(ProviderOrFamily provider) invalidate) {
  for (final provider in sessionScopedProviders) {
    invalidate(provider);
  }
}
