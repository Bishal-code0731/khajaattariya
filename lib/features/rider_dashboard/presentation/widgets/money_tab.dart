import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/account_row.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/day_bars.dart';
import '../../../../shared/widgets/error_state_view.dart';
import '../../../orders/application/order_provider.dart';
import '../../../payments/application/payment_provider.dart';
import '../../../rider/application/rider_cash_providers.dart';
import '../../../rider/application/rider_provider.dart';
import '../../../rider/application/rider_settings.dart';
import '../../../rider/domain/models/rider_week.dart';
import '../rider_history_page.dart';
import 'big_amount.dart';
import 'settlement_sheet.dart';
import 'waiting_tab.dart';

/// What the rider earned and the cash they carry.
class MoneyTab extends ConsumerWidget {
  const MoneyTab({super.key, required this.riderId});

  final String riderId;

  static const _side =
      EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.s.rider;
    final earnings = ref.watch(riderEarningsProvider(riderId));
    final rows = earnings.valueOrNull;
    final week = rows == null ? null : RiderWeek(rows, DateTime.now());

    return RefreshIndicator(
      onRefresh: () async {
        refreshRiderMoney(ref, riderId);
        await ref
            .read(riderEarningsProvider(riderId).future)
            .then<void>((_) {}, onError: (_) {});
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          if (week != null)
            Padding(padding: _side, child: _Earned(week: week))
          else if (earnings.hasError)
            AppErrorState(
                error: earnings.error,
                onRetry: () => ref.invalidate(riderEarningsProvider(riderId)))
          else
            const Padding(
                padding: _side, child: RiderSkeleton(heights: [72, 110])),
          const SizedBox(height: AppSpacing.screenHorizontal),
          Padding(padding: _side, child: _CashCard(riderId: riderId)),
          const SizedBox(height: AppSpacing.xl),
          if (week != null)
            Padding(
                padding: _side, child: _Today(riderId: riderId, week: week)),
          AccountRow(
            title: r.beforeToday,
            subtitle: r.beforeTodayHint,
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => RiderHistoryPage(riderId: riderId))),
          ),
        ],
      ),
    );
  }
}

/// Reads a rider's earnings and cash again.
void refreshRiderMoney(WidgetRef ref, String riderId) => ref
  ..invalidate(riderProfileProvider(riderId))
  ..invalidate(riderEarningsProvider(riderId))
  ..invalidate(riderCashBalanceProvider(riderId))
  ..invalidate(riderCashLedgerProvider(riderId))
  ..invalidate(riderOrdersTodayProvider(riderId));

class _Earned extends StatelessWidget {
  const _Earned({required this.week});

  final RiderWeek week;

  @override
  Widget build(BuildContext context) {
    final r = context.s.rider;
    final day = DateFormat.E(context.s.isNe ? 'ne' : 'en');
    final summary = r.earnedLine(
        week.today.length, AppFormat.money(context, week.earnedInWeek));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(r.earnedToday, style: context.text.secondary),
        BigAmount(week.earnedToday),
        Text(summary, style: context.text.secondary),
        const SizedBox(height: AppSpacing.md),
        DayBars(
          values: week.amounts,
          labels: [
            for (final d in week.days.take(6)) day.format(d),
            r.today,
          ],
          semanticLabel: summary,
          height: 84,
        ),
      ],
    );
  }
}

class _CashCard extends ConsumerWidget {
  const _CashCard({required this.riderId});

  final String riderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final text = context.text;
    final r = context.s.rider;
    final settings =
        RiderSettings.from(ref.watch(platformSettingsProvider).valueOrNull);
    final waiting = waitingToBeConfirmed(
        ref.watch(riderCashLedgerProvider(riderId)).valueOrNull ?? const []);

    return ref.watch(riderCashBalanceProvider(riderId)).when(
          skipLoadingOnReload: true,
          loading: () => const RiderSkeleton(heights: [140]),
          error: (e, _) => AppErrorState(
              error: e,
              onRetry: () => ref.invalidate(riderCashBalanceProvider(riderId))),
          data: (held) {
            final limit = settings.codCashLimit;
            final share = limit <= 0 ? 1.0 : (held / limit).clamp(0.0, 1.0);
            final near = share >= .8;
            return AppCard(
              radius: 18,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.cashYouHold, style: text.secondary),
                          Text(AppFormat.money(context, held), style: text.h1),
                        ],
                      ),
                      if (held > waiting)
                        AppButton(
                          label: r.handItIn,
                          pill: true,
                          variant: AppButtonVariant.tonal,
                          size: AppButtonSize.medium,
                          expand: false,
                          onPressed: () =>
                              showSettlementSheet(context, riderId),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusFull),
                      child: LinearProgressIndicator(
                        value: share.toDouble(),
                        minHeight: 8,
                        color: near ? p.accent : p.brand,
                        backgroundColor: p.surfaceAlt,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                      held >= limit
                          ? r.cashLimitHit
                          : near
                              ? r.cashNearLimit
                              : r.holdUpTo(AppFormat.money(context, limit)),
                      style: near
                          ? text.label.copyWith(color: p.accentText)
                          : text.secondary),
                  if (waiting > 0)
                    Text(r.pendingSettlement(AppFormat.money(context, waiting)),
                        style: text.secondary),
                ],
              ),
            );
          },
        );
  }
}

class _Today extends ConsumerWidget {
  const _Today({required this.riderId, required this.week});

  final String riderId;
  final RiderWeek week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.text;
    final r = context.s.rider;
    // Orders placed before midnight aren't in this list: they show their code.
    final names = {
      for (final o
          in ref.watch(riderOrdersTodayProvider(riderId)).valueOrNull ??
              const [])
        o.id: o.restaurantName,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(r.today, style: text.h2)),
        if (week.today.isEmpty)
          Padding(
            padding: const EdgeInsets.only(
                top: AppSpacing.xs, bottom: AppSpacing.lg),
            child: Text(r.noDeliveriesToday, style: text.secondary),
          ),
        for (final (i, e) in week.today.indexed) ...[
          if (i > 0) Divider(height: 1, color: context.palette.border),
          MoneyRow(
            title: names[e.orderId] ??
                r.orderLabel(AppFormat.orderCode(e.orderId)),
            subtitle: AppFormat.time(context, e.createdAt),
            amount: AppFormat.money(context, e.amount),
          ),
        ],
      ],
    );
  }
}

/// One line of money: what it was for, when, how much and where it stands.
class MoneyRow extends StatelessWidget {
  const MoneyRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.state,
    this.stateColor,
    this.crossedOut = false,
  });

  final String title;
  final String subtitle;
  final String amount;
  final String? state;
  final Color? stateColor;
  final bool crossedOut;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.bodyLarge),
                Text(subtitle, style: text.secondary),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount,
                  style: crossedOut
                      ? text.price.copyWith(
                          color: p.textSecondary,
                          decoration: TextDecoration.lineThrough)
                      : text.price),
              if (state != null)
                Text(state!,
                    style: text.overline
                        .copyWith(color: stateColor ?? p.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
