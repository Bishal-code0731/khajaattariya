import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/s.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/account_row.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/day_bars.dart';
import '../../../shared/widgets/dish_art.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/segmented_switch.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../application/analytics_provider.dart';
import '../domain/models/owner_restaurant.dart';
import 'more_numbers_page.dart';
import 'widgets/sales_export.dart';

/// What was sold: one number, one row of bars, the dishes people like.
class RestaurantSalesPage extends ConsumerStatefulWidget {
  const RestaurantSalesPage({super.key, required this.restaurant});

  final OwnerRestaurant restaurant;

  @override
  ConsumerState<RestaurantSalesPage> createState() =>
      _RestaurantSalesPageState();
}

class _RestaurantSalesPageState extends ConsumerState<RestaurantSalesPage> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final id = widget.restaurant.id;
    final s = context.s.restaurant;
    final sales = ref.watch(restaurantMonthlySalesProvider(id));
    final summary = ref.watch(restaurantAnalyticsSummaryProvider(id));
    void refresh() => refreshRestaurantAnalytics(ref, id);
    const side = EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal);

    return RefreshIndicator(
      onRefresh: () async => refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xxl),
        children: [
          Padding(
            padding: side,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SegmentedSwitch<int>(
                options: {1: s.rangeToday, 7: s.range7, 30: s.range30},
                value: _days,
                onChanged: (d) => setState(() => _days = d),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: side,
            child: sales.hasValue
                ? _Total(sales: sales.value!, days: _days)
                : sales.hasError
                    ? AppErrorState(error: sales.error, onRetry: refresh)
                    : const AppShimmer(height: 220),
          ),
          if (summary.valueOrNull case final summary?)
            Padding(padding: side, child: _Habits(summary: summary)),
          const SizedBox(height: AppSpacing.lg),
          AccountRow(
            title: s.moreNumbers,
            subtitle: s.moreNumbersHint,
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => MoreNumbersPage(restaurantId: id))),
          ),
          AccountRow(
            title: s.sendAsFile,
            onTap: () => shareSales(context,
                restaurantName: widget.restaurant.name,
                sales: sales.valueOrNull,
                summary: summary.valueOrNull),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.sales, required this.days});

  final List<DailySales> sales;
  final int days;

  @override
  Widget build(BuildContext context) {
    final s = context.s.restaurant;
    final text = context.text;
    final now = DateTime.now();
    final bars = days == 30 ? 30 : 7;
    final dates = [
      for (var i = bars - 1; i >= 0; i--)
        DateTime(now.year, now.month, now.day - i),
    ];
    final byDay = {
      for (final d in sales) DateTime(d.date.year, d.date.month, d.date.day): d,
    };
    final counted = days == 1 ? dates.skip(bars - 1) : dates;
    final total =
        counted.fold(0.0, (sum, d) => sum + (byDay[d]?.totalRevenue ?? 0));
    final orders =
        counted.fold(0, (sum, d) => sum + (byDay[d]?.totalOrders ?? 0));
    final weekday = DateFormat.E(context.s.isNe ? 'ne' : 'en');
    String label(int i) {
      if (i == bars - 1) return s.todayShort;
      if (bars == 7) return weekday.format(dates[i]);
      return i % 7 == 1 && i < bars - 3
          ? AppFormat.dayMonth(context, dates[i])
          : '';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppFormat.money(context, total.round()), style: text.display),
        Text(days == 1 ? s.ordersToday(orders) : s.ordersInDays(orders, days),
            style: text.secondary),
        const SizedBox(height: AppSpacing.lg),
        DayBars(
          values: [for (final d in dates) byDay[d]?.totalRevenue ?? 0],
          labels: [for (var i = 0; i < bars; i++) label(i)],
          semanticLabel:
              s.salesChartLabel(AppFormat.money(context, total.round())),
        ),
      ],
    );
  }
}

/// When people order, who comes back and what sells, over 30 days.
class _Habits extends StatelessWidget {
  const _Habits({required this.summary});

  final RestaurantAnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = context.s.restaurant;
    final text = context.text;
    if (summary.totalOrders == 0) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Text(s.noSalesBody, style: text.secondary),
      );
    }
    final hours = summary.ordersByHour.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final busiest = hours.isEmpty ? null : s.clock(hours.first.key, 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        Text(
          [
            if (busiest != null) s.busiestLine(busiest),
            if (summary.uniqueCustomers > 0)
              s.repeatLine(summary.repeatCustomers, summary.uniqueCustomers),
          ].join(' '),
          style: text.secondary,
        ),
        if (summary.topFoods.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Semantics(header: true, child: Text(s.bestSellers, style: text.h2)),
          const SizedBox(height: AppSpacing.xs),
          for (final food in summary.topFoods)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  DishPicture(
                      url: null, dish: DishKind.of(food.name), size: 48),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(food.name, style: text.h3)),
                  const SizedBox(width: AppSpacing.md),
                  Text(s.soldCount(food.quantitySold), style: text.secondary),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
