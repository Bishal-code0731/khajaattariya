import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../../shared/widgets/error_state_view.dart';
import '../../../../shared/widgets/shimmer_loader.dart';
import '../../../orders/application/order_provider.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../payments/application/payment_provider.dart';
import '../../../rider/application/rider_cash_providers.dart';
import '../../../rider/application/rider_delivery_providers.dart';
import '../../../rider/application/rider_settings.dart';
import '../../../rider/domain/models/rider_model.dart';
import 'approval_banner.dart';
import 'rider_actions.dart';
import 'settlement_sheet.dart';
import 'waiting_order_card.dart';

/// Deliver tab without a delivery: orders ready to collect, or why there are
/// none.
class WaitingTab extends StatelessWidget {
  const WaitingTab({
    super.key,
    required this.riderId,
    required this.rider,
    required this.isOnline,
    required this.isToggling,
    required this.actions,
    required this.onToggleOnline,
    required this.onOpenVehicle,
    required this.onRefresh,
  });

  final String riderId;
  final RiderModel? rider;
  final bool isOnline;
  final bool isToggling;
  final RiderActions actions;
  final VoidCallback onToggleOnline;
  final VoidCallback onOpenVehicle;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final r = context.s.rider;
    final approved = approvalStateOf(rider) == RiderApprovalState.approved;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
            AppSpacing.screenHorizontal, AppSpacing.xl),
        children: [
          if (isOnline || !approved) ...[
            Text(isOnline ? r.onlineSubtitle : r.lockedSubtitle,
                style: context.text.secondary),
            const SizedBox(height: AppSpacing.md),
          ],
          Divider(height: 1, color: context.palette.border),
          const SizedBox(height: AppSpacing.lg),
          if (!approved)
            ApprovalBanner(rider: rider, onOpenVehicle: onOpenVehicle)
          else if (!isOnline)
            AppEmptyState(
              icon: Icons.delivery_dining_outlined,
              title: r.offlineSubtitle,
              action: AppButton(
                label: r.goOnline,
                expand: false,
                isLoading: isToggling,
                onPressed: isToggling ? null : onToggleOnline,
              ),
            ),
          if (isOnline)
            _ReadyOrders(riderId: riderId, canTake: approved, actions: actions),
        ],
      ),
    );
  }
}

class _ReadyOrders extends ConsumerStatefulWidget {
  const _ReadyOrders(
      {required this.riderId, required this.canTake, required this.actions});

  final String riderId;
  final bool canTake;
  final RiderActions actions;

  @override
  ConsumerState<_ReadyOrders> createState() => _ReadyOrdersState();
}

class _ReadyOrdersState extends ConsumerState<_ReadyOrders> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Keeps "ready 4 min ago" true.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.s.rider;
    final infos =
        ref.watch(availableDeliveryInfoProvider).valueOrNull ?? const {};
    final cash =
        ref.watch(riderCashBalanceProvider(widget.riderId)).valueOrNull;
    final settings =
        RiderSettings.from(ref.watch(platformSettingsProvider).valueOrNull);

    Widget card(OrderModel order) {
      final info = infos[order.id];
      return WaitingOrderCard(
        key: ValueKey(order.id),
        order: order,
        settings: settings,
        info: info,
        cashInHand: cash,
        canTake: widget.canTake,
        onTake: () => widget.actions.take(order,
            collectsCash: collectsCash(order, info), settings: settings),
        onHandIn: () => showSettlementSheet(context, widget.riderId),
      );
    }

    return ref.watch(availableOrdersProvider).when(
          skipLoadingOnReload: true,
          loading: () => const RiderSkeleton(heights: [220, 220]),
          error: (e, _) => AppErrorState(
              error: e, onRetry: () => ref.invalidate(availableOrdersProvider)),
          data: (orders) => orders.isEmpty
              ? AppEmptyState(
                  icon: Icons.delivery_dining_outlined,
                  title: r.noOrdersTitle,
                  subtitle: r.noOrdersBody,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                        header: true,
                        child: Text(r.readyToCollect, style: context.text.h2)),
                    const SizedBox(height: AppSpacing.md),
                    LayoutBuilder(builder: (context, box) {
                      const gap = AppSpacing.md;
                      final two = box.maxWidth >= 640 && orders.length > 1;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final o in orders)
                            SizedBox(
                                width: two
                                    ? (box.maxWidth - gap) / 2
                                    : box.maxWidth,
                                child: card(o)),
                        ],
                      );
                    }),
                  ],
                ),
        );
  }
}

/// Blocks shown while a rider page loads.
class RiderSkeleton extends StatelessWidget {
  const RiderSkeleton({super.key, required this.heights});

  final List<double> heights;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final h in heights)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppShimmer(
                  height: h, borderRadius: BorderRadius.circular(18)),
            ),
        ],
      );
}
