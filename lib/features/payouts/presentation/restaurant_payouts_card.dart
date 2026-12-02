import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_card.dart';
import '../application/payouts_providers.dart';
import '../domain/payout_models.dart';

class RestaurantPayoutsCard extends ConsumerWidget {
  const RestaurantPayoutsCard({super.key, required this.restaurantId});
  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.ops;
    final p = context.palette;
    final text = context.text;
    final summary =
        ref.watch(restaurantPayoutSummaryProvider(restaurantId)).valueOrNull ??
            PayoutSummary.empty;
    final history =
        ref.watch(restaurantPayoutsProvider(restaurantId)).valueOrNull ??
            const <RestaurantPayout>[];

    Widget line(String label, String value, {bool strong = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(
                child: Text(label, style: strong ? text.label : text.caption)),
            Text(value, style: strong ? text.price : text.body),
          ]),
        );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(Icons.account_balance_outlined, color: p.brand),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(s.payoutsTitle, style: text.h3)),
          ]),
          Text(s.payoutsSubtitle, style: text.caption),
          const SizedBox(height: AppSpacing.md),
          Text(s.unsettled, style: text.overline),
          const SizedBox(height: AppSpacing.xs),
          line(s.ordersCount(summary.ordersCount), ''),
          line(s.grossSales, AppFormat.money(context, summary.grossSales)),
          line(s.commissionPlain,
              '− ${AppFormat.money(context, summary.commission)}'),
          Divider(color: p.border),
          line(s.netAmount, AppFormat.money(context, summary.netAmount),
              strong: true),
          const SizedBox(height: AppSpacing.lg),
          Text(s.payoutHistory, style: text.overline),
          const SizedBox(height: AppSpacing.xs),
          if (history.isEmpty)
            Text(s.noPayoutsHint, style: text.caption)
          else
            for (final payout in history.take(6))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(children: [
                  Icon(
                      payout.isPaid
                          ? Icons.check_circle_rounded
                          : Icons.schedule_rounded,
                      size: 18,
                      color: payout.isPaid ? p.success : p.warning),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      [
                        AppFormat.date(context, payout.createdAt),
                        s.ordersCount(payout.ordersCount),
                        payout.isPaid ? s.statusPaid : s.statusPending,
                        if (payout.reference != null)
                          s.reference(payout.reference!),
                      ].join(' · '),
                      style: text.caption,
                    ),
                  ),
                  Text(AppFormat.money(context, payout.netAmount),
                      style: text.label),
                ]),
              ),
        ],
      ),
    );
  }
}
