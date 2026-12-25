import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/errors/user_message.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../orders/application/order_provider.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../rider/application/rider_cash_providers.dart';
import '../../../rider/application/rider_delivery_providers.dart';
import '../../../rider/application/rider_settings.dart';

Uri mapsUri(String address, {double? lat, double? lng}) {
  if (lat != null && lng != null) {
    return Uri.https('www.google.com', '/maps/dir/',
        {'api': '1', 'destination': '$lat,$lng'});
  }
  final query = address.toLowerCase().contains('attariya')
      ? address
      : '$address, Attariya, Kailali';
  return Uri.https(
      'www.google.com', '/maps/search/', {'api': '1', 'query': query});
}

Future<void> openAddressInMaps(BuildContext context, String address,
    {double? lat, double? lng}) async {
  final uri = mapsUri(address, lat: lat, lng: lng);
  final failMessage = context.s.rider.couldNotOpenMaps;
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    AppSnackbar.error(context, UserFacingException(failMessage));
  }
}

/// Everything a rider can do with a delivery. Speaks through the whole page,
/// because the card or step that was tapped is gone once the order moves on.
class RiderActions {
  const RiderActions(this.context, this.ref, this.riderId);

  final BuildContext context;
  final WidgetRef ref;
  final String riderId;

  OrderStatusNotifier get _orders =>
      ref.read(orderStatusNotifierProvider.notifier);

  void _showFailure() {
    AppSnackbar.error(
        context,
        ref.read(orderStatusNotifierProvider).error ??
            UserFacingException(context.s.common.errGeneric));
  }

  Future<void> take(OrderModel order,
      {required bool collectsCash, required RiderSettings settings}) async {
    final r = context.s.rider;
    final limit =
        r.cashLimitReached(AppFormat.money(context, settings.codCashLimit));
    bool overLimit(double? cash) =>
        collectsCash &&
        cash != null &&
        settings.wouldExceedLimit(
            cashInHand: cash, orderTotal: order.totalAmount);

    if (overLimit(ref.read(riderCashBalanceProvider(riderId)).valueOrNull)) {
      return AppSnackbar.warning(context, limit);
    }
    final ok = await _orders.assignRider(order.id, riderId);
    if (!context.mounted) return;
    if (ok) {
      ref.invalidate(riderOrdersTodayProvider(riderId));
      return AppSnackbar.success(context, r.takenSuccess);
    }
    final error = ref.read(orderStatusNotifierProvider).error;
    if (error is! AppError || error.kind != AppErrorKind.orderTaken) {
      return _showFailure();
    }
    // The server says the same when the rider holds too much cash.
    ref
      ..invalidate(availableOrdersProvider)
      ..invalidate(riderCashBalanceProvider(riderId));
    final cash = await ref
        .read(riderCashBalanceProvider(riderId).future)
        .then<double?>((v) => v, onError: (_) => null);
    if (!context.mounted) return;
    AppSnackbar.warning(context, overLimit(cash) ? limit : r.alreadyTaken);
  }

  Future<bool> confirmPickUp() {
    final r = context.s.rider;
    return AppDialog.confirm(
      context,
      title: r.confirmPickupTitle,
      message: r.confirmPickupMessage,
      confirmLabel: r.haveFood,
      icon: Icons.shopping_bag_outlined,
    );
  }

  Future<void> pickUp(OrderModel order) async {
    final ok = await _orders.updateStatus(order.id, OrderStatus.pickedUp);
    if (!context.mounted) return;
    ok
        ? AppSnackbar.success(context, context.s.rider.pickedUpSuccess)
        : _showFailure();
  }

  /// When the customer was told, or null when that failed. The step says so
  /// itself: a message here would cover the button the rider needs next.
  Future<DateTime?> arrive(OrderModel order) async {
    try {
      return await ref
          .read(riderDeliveryRepositoryProvider)
          .markArrived(order.id);
    } catch (e) {
      if (context.mounted) AppSnackbar.error(context, e);
      return null;
    }
  }

  /// [cash] is what the customer pays at the door, if anything.
  Future<bool> confirmDelivered({double? cash}) {
    final r = context.s.rider;
    return AppDialog.confirm(
      context,
      title: r.confirmDeliveredTitle,
      message: cash == null
          ? r.confirmDeliveredOnline
          : r.confirmDeliveredCash(AppFormat.money(context, cash)),
      confirmLabel: r.markDelivered,
      icon: Icons.check_circle_outline_rounded,
    );
  }

  Future<void> deliver(OrderModel order) async {
    final ok = await _orders.updateStatus(order.id, OrderStatus.delivered);
    if (!context.mounted) return;
    ok
        ? AppSnackbar.success(context, context.s.rider.deliveredSuccess)
        : _showFailure();
  }

  /// Why the delivery failed, once the rider is sure.
  Future<String?> askWhyFailed() async {
    final s = context.s.ops;
    final reason = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
                    0, AppSpacing.screenHorizontal, AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.failedTitle, style: ctx.text.h2),
                    const SizedBox(height: AppSpacing.xs),
                    Text(s.failedHint, style: ctx.text.secondary),
                  ],
                ),
              ),
              for (final r in s.failedReasons)
                DecoratedBox(
                  decoration: BoxDecoration(
                      border:
                          Border(top: BorderSide(color: ctx.palette.border))),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal),
                    title: Text(r, style: ctx.text.bodyLarge),
                    onTap: () => Navigator.of(ctx).pop(r),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (reason == null || !context.mounted) return null;
    final sure = await AppDialog.confirm(
      context,
      title: s.reportFailed,
      message: s.failedConfirm(reason),
      confirmLabel: s.reportFailed,
      destructive: true,
      icon: Icons.report_outlined,
    );
    return sure ? reason : null;
  }

  Future<void> reportFailed(OrderModel order, String reason) async {
    try {
      await ref
          .read(riderDeliveryRepositoryProvider)
          .reportFailedDelivery(order.id, reason);
      if (context.mounted) {
        AppSnackbar.success(context, context.s.ops.failedDone);
      }
    } catch (e) {
      if (context.mounted) AppSnackbar.error(context, e);
    }
  }

  Future<bool> confirmGiveBack() {
    final r = context.s.rider;
    return AppDialog.confirm(
      context,
      title: r.releaseTitle,
      message: r.releaseMessage,
      confirmLabel: r.releaseConfirm,
      destructive: true,
      icon: Icons.undo_rounded,
    );
  }

  Future<void> giveBack(OrderModel order) async {
    final ok = await _orders.releaseDelivery(order.id);
    if (!context.mounted) return;
    if (!ok) return _showFailure();
    ref
      ..invalidate(riderActiveOrderProvider(riderId))
      ..invalidate(availableOrdersProvider)
      ..invalidate(riderOrdersTodayProvider(riderId));
    AppSnackbar.success(context, context.s.rider.releasedSuccess);
  }
}
