import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/order_items_list.dart';
import '../../../../shared/widgets/said_note.dart';
import '../../../orders/application/order_operations_providers.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../rider/application/rider_delivery_providers.dart';
import 'delivery_step.dart';
import 'rider_actions.dart';
import 'road_strip.dart';
import 'tall_button.dart';

/// Step 1: go to the restaurant, check the food and take it.
class PickUpStep extends ConsumerStatefulWidget {
  const PickUpStep({
    super.key,
    required this.order,
    required this.riderId,
    required this.actions,
    required this.onRefresh,
  });

  final OrderModel order;
  final String riderId;
  final RiderActions actions;
  final Future<void> Function() onRefresh;

  @override
  ConsumerState<PickUpStep> createState() => _PickUpStepState();
}

class _PickUpStepState extends ConsumerState<PickUpStep> {
  bool _busy = false;

  Future<void> _pickUp() async {
    if (!await widget.actions.confirmPickUp() || !mounted) return;
    setState(() => _busy = true);
    await widget.actions.pickUp(widget.order);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final r = context.s.rider;
    final order = widget.order;
    final info =
        ref.watch(activeDeliveryInfoProvider(widget.riderId)).valueOrNull;
    final shop = ref
        .watch(orderContactsProvider(order.id, order.riderId))
        .valueOrNull
        ?.restaurant;
    final address = (info?.restaurantAddress ?? shop?.address ?? '').trim();
    final note = order.notes?.trim() ?? '';

    return DeliveryStep(
      stop: RoadStop.shop,
      name: order.restaurantName,
      address: address,
      phone: info?.restaurantPhone ?? order.restaurantPhone ?? shop?.phone,
      onMap: address.isEmpty && order.restaurantLat == null
          ? null
          : () => openAddressInMaps(
              context, '${order.restaurantName}, $address',
              lat: order.restaurantLat, lng: order.restaurantLng),
      onRefresh: widget.onRefresh,
      actions: [
        if (order.status == OrderStatus.assigned)
          TallButton(
            label: r.haveFood,
            height: 60,
            isLoading: _busy,
            onPressed: _busy ? null : _pickUp,
          ),
      ],
      children: [
        const SizedBox(height: AppSpacing.xl),
        Text(r.checkFood, style: context.text.h2),
        Text(r.orderLabel(AppFormat.orderCode(order.id)),
            style: context.text.secondary),
        const SizedBox(height: AppSpacing.sm),
        LargeOrderItems(items: order.items),
        if (note.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          SaidNote(note),
        ],
      ],
    );
  }
}
