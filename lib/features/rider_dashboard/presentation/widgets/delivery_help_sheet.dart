import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/account_row.dart';
import '../../../../shared/widgets/order_items_list.dart';
import '../../../../shared/widgets/phone_call.dart';
import '../../../orders/application/order_operations_providers.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../payments/application/payment_provider.dart';
import '../../../rider/application/rider_delivery_providers.dart';
import '../../../rider/application/rider_provider.dart';
import '../../../rider/application/rider_settings.dart';
import 'office_help_sheet.dart';
import 'online_switch.dart';

/// Everything a rider may need besides the step on screen. True when they want
/// to give [order] back.
Future<bool> showDeliveryHelp(
  BuildContext context, {
  required OrderModel order,
  required String riderId,
  required VoidCallback onToggleOnline,
}) async {
  final giveBack = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _DeliveryHelp(
        order: order, riderId: riderId, onToggleOnline: onToggleOnline),
  );
  return giveBack ?? false;
}

class _DeliveryHelp extends ConsumerWidget {
  const _DeliveryHelp(
      {required this.order,
      required this.riderId,
      required this.onToggleOnline});

  final OrderModel order;
  final String riderId;
  final VoidCallback onToggleOnline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.text;
    final r = context.s.rider;
    final ops = context.s.ops;
    final settings =
        RiderSettings.from(ref.watch(platformSettingsProvider).valueOrNull);
    final info = ref.watch(activeDeliveryInfoProvider(riderId)).valueOrNull;
    final contacts =
        ref.watch(orderContactsProvider(order.id, order.riderId)).valueOrNull;
    final online = ref.watch(riderOnlineNotifierProvider);
    final pickedUp = order.status == OrderStatus.pickedUp;

    // The step itself already calls the one the rider is heading to.
    final (name, phone, address) = pickedUp
        ? (
            order.restaurantName,
            info?.restaurantPhone ?? order.restaurantPhone,
            info?.restaurantAddress
          )
        : (
            contacts?.customer?.name ?? '',
            contacts?.customer?.phone,
            order.deliveryAddress
          );

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
                  AppSpacing.screenHorizontal, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.s.account.help, style: text.h1),
                  Text(r.orderLabel(AppFormat.orderCode(order.id)),
                      style: text.secondary),
                ],
              ),
            ),
            ...officeRows(context, settings.supportPhone),
            if ((phone ?? '').trim().isNotEmpty)
              AccountRow(
                  title: ops.callPerson(name.isEmpty ? ops.roleCustomer : name),
                  subtitle: address,
                  onTap: () => callPhoneNumber(context, phone!)),
            AccountRow(
              title:
                  online.valueOrNull ?? false ? r.onlineTitle : r.offlineTitle,
              trailing: OnlineSwitch(
                isOnline: online.valueOrNull ?? false,
                isBusy: online.isLoading,
                canGoOnline: true,
                onToggle: onToggleOnline,
              ),
            ),
            if (pickedUp)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
                    AppSpacing.lg, AppSpacing.screenHorizontal, AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.whatsInTheBag, style: text.h3),
                    const SizedBox(height: AppSpacing.xs),
                    OrderItemsList(items: order.items),
                  ],
                ),
              ),
            if (order.status == OrderStatus.assigned)
              AccountRow(
                  title: r.giveBack,
                  subtitle: r.giveBackHint,
                  onTap: () => Navigator.of(context).pop(true)),
          ],
        ),
      ),
    );
  }
}
