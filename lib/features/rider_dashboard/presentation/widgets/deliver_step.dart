import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../orders/application/order_operations_providers.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../payments/application/payment_provider.dart';
import '../../../rider/application/rider_delivery_providers.dart';
import 'big_amount.dart';
import 'delivery_step.dart';
import 'rider_actions.dart';
import 'road_strip.dart';
import 'tall_button.dart';
import 'waiting_order_card.dart';

enum _Busy { arriving, delivering, reporting }

/// Step 2: go to the customer, say you are there, then hand over the food.
class DeliverStep extends ConsumerStatefulWidget {
  const DeliverStep({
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
  ConsumerState<DeliverStep> createState() => _DeliverStepState();
}

class _DeliverStepState extends ConsumerState<DeliverStep> {
  Timer? _tick;
  _Busy? _busy;

  /// Known from the answer before the order itself has caught up.
  DateTime? _arrivedAt;
  bool _arriveFailed = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _while(_Busy what, Future<void> Function() job) async {
    setState(() => _busy = what);
    await job();
    if (mounted) setState(() => _busy = null);
  }

  Future<void> _arrive() => _while(_Busy.arriving, () async {
        final at = await widget.actions.arrive(widget.order);
        _arrivedAt = at;
        _arriveFailed = at == null;
      });

  Future<void> _deliver(bool cash) async {
    final sure = await widget.actions
        .confirmDelivered(cash: cash ? widget.order.totalAmount : null);
    if (!sure || !mounted) return;
    await _while(_Busy.delivering, () => widget.actions.deliver(widget.order));
  }

  Future<void> _report() async {
    final reason = await widget.actions.askWhyFailed();
    if (reason == null || !mounted) return;
    await _while(_Busy.reporting,
        () => widget.actions.reportFailed(widget.order, reason));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final r = context.s.rider;
    final order = widget.order;
    final info =
        ref.watch(activeDeliveryInfoProvider(widget.riderId)).valueOrNull;
    final cash = collectsCash(order, info);
    final customer = ref
        .watch(orderContactsProvider(order.id, order.riderId))
        .valueOrNull
        ?.customer;
    final name = customer?.name.trim() ?? '';
    final firstName = name.split(RegExp(r'\s+')).first;
    final address = order.deliveryAddress?.trim() ?? '';
    final note = order.notes?.trim() ?? '';
    final arrivedAt = order.arrivedAt ?? _arrivedAt;

    final deliver = TallButton(
      label: cash ? r.foodGivenCash : r.foodGiven,
      height: 60,
      soft: arrivedAt == null,
      isLoading: _busy == _Busy.delivering,
      onPressed: _busy != null ? null : () => _deliver(cash),
    );

    return DeliveryStep(
      stop: arrivedAt == null ? RoadStop.onTheWay : RoadStop.door,
      name: name.isEmpty ? context.s.ops.roleCustomer : name,
      address: address.isEmpty ? r.noAddress : address,
      note: note,
      phone: customer?.phone,
      onMap: address.isEmpty && order.deliveryLat == null
          ? null
          : () => openAddressInMaps(context, address,
              lat: order.deliveryLat, lng: order.deliveryLng),
      onRefresh: widget.onRefresh,
      actions: [
        if (arrivedAt == null)
          TallButton(
            label: r.atTheDoor,
            height: 60,
            isLoading: _busy == _Busy.arriving,
            onPressed: _busy != null ? null : _arrive,
          ),
        // Saying "I'm here" must never stand in the way of the hand-over.
        if (arrivedAt != null || _arriveFailed) deliver,
      ],
      children: [
        const SizedBox(height: AppSpacing.lg),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
              color: cash ? p.accentSoft : p.surfaceAlt,
              borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: cash
                ? [
                    Text(r.collectCashTitle, style: text.body),
                    BigAmount(order.totalAmount),
                  ]
                : [
                    Text(r.alreadyPaid, style: text.h2),
                    Text(r.nothingToCollect, style: text.secondary),
                  ],
          ),
        ),
        if (arrivedAt != null) ...[
          const SizedBox(height: AppSpacing.lg),
          _Arrived(
            title: order.customerComingAt == null
                ? r.toldYouAreHere(name.isEmpty ? r.theCustomer : firstName)
                : r.comingOut(name.isEmpty ? r.theCustomerStart : firstName),
            subtitle: r.youArrivedAt(AppFormat.time(context, arrivedAt)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Divider(height: 1, color: p.border),
          const SizedBox(height: AppSpacing.md),
          _cantReach(name.isEmpty ? r.theCustomer : firstName, arrivedAt),
        ],
      ],
    );
  }

  Widget _cantReach(String name, DateTime arrivedAt) {
    final r = context.s.rider;
    final settings = ref.watch(platformSettingsProvider).valueOrNull;
    final wait =
        int.tryParse(settings?['unreachable_wait_minutes'] ?? '') ?? 10;
    final waited = DateTime.now().difference(arrivedAt.toLocal());
    final left = (wait - waited.inSeconds / 60).ceil();
    if (left > 0) {
      return Text(r.cantReachIn(name, left), style: context.text.secondary);
    }
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        Text(r.cantReach(name), style: context.text.bodyLarge),
        AppButton(
          label: r.reportIt,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.medium,
          expand: false,
          isLoading: _busy == _Busy.reporting,
          onPressed: _busy != null ? null : _report,
        ),
      ],
    );
  }
}

/// Tick, what the customer knows, and since when the rider waits.
class _Arrived extends StatelessWidget {
  const _Arrived({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.check_rounded, color: context.palette.brand),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.h3),
                  Text(subtitle, style: context.text.secondary),
                ],
              ),
            ),
          ],
        ),
      );
}
