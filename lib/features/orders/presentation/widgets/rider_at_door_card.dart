import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/scenes/door_scene.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/phone_call.dart';
import '../../application/order_operations_providers.dart';
import '../../domain/models/order_model.dart';

/// True while the rider waits outside.
bool riderIsAtDoor(OrderModel order) =>
    order.status == OrderStatus.pickedUp && order.arrivedAt != null;

/// Tells the customer who is at the door, what to pay and how to reach them.
class RiderAtDoorCard extends ConsumerStatefulWidget {
  const RiderAtDoorCard(
      {super.key, required this.order, this.sceneHeight = 220});

  final OrderModel order;

  /// 0 leaves the picture out.
  final double sceneHeight;

  @override
  ConsumerState<RiderAtDoorCard> createState() => _RiderAtDoorCardState();
}

class _RiderAtDoorCardState extends ConsumerState<RiderAtDoorCard> {
  bool _telling = false;
  bool _told = false;

  Future<void> _tellRider() async {
    setState(() => _telling = true);
    try {
      await ref
          .read(orderOperationsRepositoryProvider)
          .tellRiderComing(widget.order.id);
      if (mounted) setState(() => _told = true);
    } catch (_) {
      if (mounted) {
        AppSnackbar.warning(context, context.s.orders.doorTellFailed);
      }
    } finally {
      if (mounted) setState(() => _telling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = context.s.orders;
    final text = context.text;
    final told = _told || widget.order.customerComingAt != null;
    final order = widget.order;
    final rider = ref
        .watch(orderContactsProvider(order.id, order.riderId))
        .valueOrNull
        ?.rider;
    final name = rider?.name.trim().split(RegExp(r'\s+')).first ?? '';
    final canCall = rider != null && rider.hasPhone;
    final money = AppFormat.money(context, order.totalAmount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.sceneHeight > 0) DoorScene(height: widget.sceneHeight),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                    name.isEmpty ? o.doorTitleNoName : o.doorTitle(name),
                    style: text.h2),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                order.isPaid
                    ? o.doorPaid
                    : order.paymentMethod == OrderPaymentMethod.cash
                        ? o.doorCash(money)
                        : o.doorCollect,
                style: text.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  if (canCall) ...[
                    Expanded(
                      child: AppButton(
                        label: context.s.common.call,
                        leadingIcon: Icons.call_outlined,
                        variant: AppButtonVariant.outline,
                        size: AppButtonSize.medium,
                        onPressed: () => callPhoneNumber(context, rider.phone!),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: AppButton(
                      label: told ? o.doorTold : o.doorComing,
                      leadingIcon: told ? Icons.check_rounded : null,
                      size: AppButtonSize.medium,
                      isLoading: _telling,
                      onPressed: told || _telling ? null : _tellRider,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
