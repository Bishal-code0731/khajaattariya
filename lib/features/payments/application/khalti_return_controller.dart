import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/network/payment_deeplink_listener.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/navigation_extensions.dart';
import '../../../core/router/route_names.dart';
import '../../../core/utils/app_logger.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../auth/application/auth_provider.dart';
import '../../orders/presentation/order_receipt_screen.dart';
import 'payment_provider.dart';

/// Finishes a Khalti payment when the customer returns and the payment screen
/// is no longer open, e.g. because the phone closed the app meanwhile.
final khaltiReturnProvider = Provider<void>((ref) {
  if (kIsWeb) return;

  Future<void> finish(String pidx) async {
    try {
      final user = await ref.read(authStateProvider.future);
      if (user == null) return;
      final notifier = ref.read(paymentNotifierProvider.notifier);
      final result = await notifier.checkKhaltiPayment(pidx: pidx);
      final orderIds = ref.read(paymentNotifierProvider).khaltiOrderIds;
      notifier.reset();
      ref.invalidate(customerPaymentsProvider(user.id));

      final received =
          result == KhaltiCheckResult.received && orderIds.isNotEmpty;
      final router = ref.read(appRouterProvider);
      router.go(received ? receiptLocation(orderIds) : RouteNames.orders);

      final context = router.appContext;
      if (received || context == null || !context.mounted) return;
      final o = context.s.orders;
      switch (result) {
        case KhaltiCheckResult.received:
          AppSnackbar.success(context, o.khaltiReceived);
        case KhaltiCheckResult.refunding:
          AppSnackbar.info(context, o.khaltiRefunding);
        case KhaltiCheckResult.needsReview:
          AppSnackbar.warning(context, o.khaltiNeedsReview);
        case KhaltiCheckResult.pending:
          AppSnackbar.warning(context, o.khaltiStillPending);
        case KhaltiCheckResult.failed:
          AppSnackbar.error(context, o.khaltiFailed);
        case KhaltiCheckResult.cancelled:
          break;
      }
    } catch (e) {
      AppLogger.warning('payment', 'khalti return failed: $e');
    }
  }

  ref.read(paymentDeepLinkListenerProvider).listen(finish);
});
