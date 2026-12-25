import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/error_state_view.dart';
import '../../../../shared/widgets/shimmer_loader.dart';
import '../../../rider/application/rider_provider.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_order_row.dart';
import '../widgets/admin_place.dart';
import '../widgets/admin_rows.dart';

const _side = AppSpacing.screenHorizontal;

/// The day in one line of numbers, what waits for the admin, and the orders
/// that are running.
class TodaySection extends ConsumerWidget {
  const TodaySection({super.key, required this.onOpen});

  final ValueChanged<AdminPlace> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(adminOverviewProvider);
    Future<void> refresh() {
      ref
        ..invalidate(adminOrdersProvider)
        ..invalidate(adminRefundsProvider);
      return ref.refresh(adminOverviewProvider.future);
    }

    if (overview.hasError && !overview.hasValue) {
      return AppErrorState(error: overview.error, onRetry: refresh);
    }
    final data = overview.valueOrNull;
    final waiting = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeading(context.s.admin.waitingForYou),
        if (data == null) const _Loading() else _Waiting(data, onOpen: onOpen),
      ],
    );
    final orders = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeading(context.s.admin.ordersNow),
        _Running(onAll: () => onOpen(AdminPlace.orders)),
      ],
    );
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          _Numbers(data),
          if (Responsive.isDesktop(context))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: waiting),
                const SizedBox(width: AppSpacing.lg),
                Expanded(flex: 6, child: orders),
              ],
            )
          else ...[
            waiting,
            orders,
          ],
        ],
      ),
    );
  }
}

class _Numbers extends ConsumerWidget {
  const _Numbers(this.data);

  final AdminOverview? data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    final wide = Responsive.isDesktop(context);
    final o = data;
    final padding = EdgeInsets.fromLTRB(
        _side, wide ? AppSpacing.sm : AppSpacing.xs, _side, 0);
    if (o == null) {
      return Padding(padding: padding, child: const AppShimmer(height: 54));
    }
    // Only when the riders were already loaded, so no extra request is made.
    final online = wide && ref.exists(allRidersProvider)
        ? ref
            .watch(allRidersProvider)
            .valueOrNull
            ?.where((r) => r.isApproved && r.isOnline)
            .length
        : null;
    final numbers = [
      ('${o.ordersToday}', s.numOrders(o.ordersToday)),
      (AppFormat.money(context, o.deliveredValueToday), s.numDelivered),
      ('${o.activeRestaurants}', s.numRestaurants(o.activeRestaurants)),
      if (online != null) ('$online', s.numRidersOnline(online)),
    ];
    return Padding(
      padding: padding,
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: wide ? WrapAlignment.start : WrapAlignment.spaceBetween,
          spacing: wide ? 72 : AppSpacing.lg,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (value, label) in numbers)
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value,
                        style: context.text.h1.copyWith(
                            fontSize: wide ? 34 : null, height: 1.25)),
                    Text(label, style: context.text.secondary),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Waiting extends ConsumerWidget {
  const _Waiting(this.data, {required this.onOpen});

  final AdminOverview data;
  final ValueChanged<AdminPlace> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    final o = data;
    final refunds = o.pendingRefunds == 0
        ? null
        : ref.watch(adminRefundsProvider).valueOrNull;
    final toDecide = refunds
            ?.where((r) => r.status == 'pending')
            .fold<double>(0, (sum, r) => sum + r.amount) ??
        0;
    final rows = [
      (AdminPlace.restaurants, s.restaurantsJoining(o.pendingRestaurants)),
      (AdminPlace.riders, s.ridersJoining(o.pendingRiders)),
      (
        AdminPlace.refunds,
        [
          s.refundsToDecide(o.pendingRefunds),
          if (toDecide > 0) AppFormat.money(context, toDecide),
        ].join(', ')
      ),
      (
        AdminPlace.cash,
        s.cashHandedIn(o.pendingSettlements,
            AppFormat.money(context, o.pendingSettlementAmount))
      ),
      (AdminPlace.help, s.customersNeedHelp(o.openTickets)),
    ].where((r) => r.$1.waiting(o) > 0);
    if (rows.isEmpty) return AdminLine(s.nothingWaiting);
    return Column(
      children: withLines([
        for (final (place, words) in rows)
          _WaitingRow(
              count: place.waiting(o),
              words: words,
              onTap: () => onOpen(place)),
      ]),
    );
  }
}

class _WaitingRow extends StatelessWidget {
  const _WaitingRow(
      {required this.count, required this.words, required this.onTap});

  final int count;
  final String words;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(
                horizontal: _side, vertical: AppSpacing.sm),
            child: Row(children: [
              Container(
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                decoration: ShapeDecoration(
                    color: p.accentSoft, shape: const StadiumBorder()),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text('$count', style: context.text.offer),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(words, style: context.text.bodyLarge)),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.chevron_right_rounded, color: p.textSecondary),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Running extends ConsumerWidget {
  const _Running({required this.onAll});

  static const _shown = 6;

  final VoidCallback onAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    final async = ref.watch(adminOrdersProvider);
    if (!async.hasValue) {
      return async.hasError
          ? AppErrorState(
              error: async.error,
              onRetry: () => ref.invalidate(adminOrdersProvider))
          : const _Loading();
    }
    final running = runningFirstLate(async.requireValue);
    if (running.isEmpty) return AdminLine(s.noOrdersNow);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...withLines([
          for (final o in running.take(_shown))
            AdminOrderRow(o, key: ValueKey(o.id)),
        ]),
        if (running.length > _shown)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: AppButton(
                label: s.allRunning(running.length),
                variant: AppButtonVariant.text,
                size: AppButtonSize.medium,
                expand: false,
                onPressed: onAll,
              ),
            ),
          ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.fromLTRB(_side, AppSpacing.md, _side, 0),
        child: Column(children: [
          AppShimmer(height: 34),
          SizedBox(height: AppSpacing.xl),
          AppShimmer(height: 34),
          SizedBox(height: AppSpacing.xl),
          AppShimmer(height: 34),
        ]),
      );
}
