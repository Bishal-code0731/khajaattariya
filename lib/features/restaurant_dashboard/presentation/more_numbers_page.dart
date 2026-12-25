import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/account_row.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../../../shared/widgets/work_scaffold.dart';
import '../application/analytics_provider.dart';
import 'order_prep_gantt_view.dart';
import 'widgets/analytics_charts.dart';

/// The rest of the numbers, for owners who want them.
class MoreNumbersPage extends ConsumerWidget {
  const MoreNumbersPage({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.restaurant;
    final sales = ref.watch(restaurantMonthlySalesProvider(restaurantId));
    final summary = ref.watch(restaurantAnalyticsSummaryProvider(restaurantId));
    void refresh() => refreshRestaurantAnalytics(ref, restaurantId);
    final error = sales.hasError
        ? sales.error
        : summary.hasError
            ? summary.error
            : null;
    final ready = sales.hasValue && summary.hasValue;

    return Scaffold(
      appBar: AppTopBar(
          title: s.moreNumbers,
          subtitle: s.last30Days,
          contentWidth: WorkScaffold.pageWidth),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: WorkScaffold.pageWidth),
          child: RefreshIndicator(
            onRefresh: () async => refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              children: [
                if (ready)
                  ..._numbers(context, sales.value!, summary.value!)
                else if (error != null)
                  AppErrorState(error: error, onRetry: refresh)
                else
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.screenHorizontal),
                    child: AppShimmer(height: 320),
                  ),
                AccountRow(
                  title: s.timelineTitle,
                  subtitle: s.timelineSubtitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppTopBar(title: s.timelineTitle),
                        body: OrderPrepGanttView(restaurantId: restaurantId),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _numbers(BuildContext context, List<DailySales> sales,
      RestaurantAnalyticsSummary summary) {
    final s = context.s.restaurant;
    final text = context.text;
    Widget number(String label, String value) => Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
              border:
                  Border(bottom: BorderSide(color: context.palette.border))),
          child: Row(children: [
            Expanded(child: Text(label, style: text.bodyLarge)),
            Text(value, style: text.price),
          ]),
        );
    Widget chart(ChartCard card) => Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
              AppSpacing.lg, AppSpacing.screenHorizontal, 0),
          child: card,
        );
    final rate = (summary.cancellationRate * 100).toStringAsFixed(1);
    return [
      number(
          s.kpiAverageOrder,
          AppFormat.money(
              context, SalesKpis.fromDaily(sales).averageOrderValue.round())),
      number(s.kpiCancelled, '${summary.cancelledOrders} ($rate%)'),
      number(s.kpiCustomers, '${summary.uniqueCustomers}'),
      number(s.kpiCameBack, '${summary.repeatCustomers}'),
      if (summary.totalOrders == 0)
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Text(s.notEnoughHistory, style: text.secondary),
        )
      else ...[
        chart(ChartCard(
          title: s.chartPeakHours,
          hint: s.chartPeakHoursHint,
          child: PeakHoursBarChart(ordersByHour: summary.ordersByHour),
        )),
        chart(ChartCard(
            title: s.chartOutcomes, child: OutcomesDonut(summary: summary))),
      ],
      if (sales.isNotEmpty)
        chart(ChartCard(
            title: s.chartRevenue, child: RevenueLineChart(sales: sales))),
      const SizedBox(height: AppSpacing.xl),
    ];
  }
}
