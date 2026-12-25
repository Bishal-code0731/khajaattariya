import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/text_tabs.dart';
import '../../../shared/widgets/work_scaffold.dart';
import '../../rider/application/rider_cash_providers.dart';
import '../../rider/application/rider_provider.dart';
import '../../rider/domain/entities/cash_entry.dart';
import '../../rider/domain/models/rider_earning_model.dart';
import '../../rider/domain/models/rider_week.dart';
import 'widgets/money_tab.dart';
import 'widgets/waiting_tab.dart';

/// Every earning before today, and all cash collected and handed in.
class RiderHistoryPage extends ConsumerStatefulWidget {
  const RiderHistoryPage({super.key, required this.riderId});

  final String riderId;

  @override
  ConsumerState<RiderHistoryPage> createState() => _RiderHistoryPageState();
}

class _RiderHistoryPageState extends ConsumerState<RiderHistoryPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final r = context.s.rider;
    return Scaffold(
      appBar: AppTopBar(
          title: r.beforeTodayShort,
          large: true,
          contentWidth: WorkScaffold.pageWidth),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: WorkScaffold.pageWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextTabs(
                tabs: [TextTab(r.earnings), TextTab(r.cash)],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => refreshRiderMoney(ref, widget.riderId),
                  child: _tab == 0 ? _earnings(context) : _cash(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _earnings(BuildContext context) {
    final r = context.s.rider;
    final id = widget.riderId;
    final rider = ref.watch(riderProfileProvider(id)).valueOrNull;
    return _list<RiderEarningModel>(
      ref
          .watch(riderEarningsProvider(id))
          .whenData((rows) => RiderWeek(rows, DateTime.now()).before),
      onRetry: () => ref.invalidate(riderEarningsProvider(id)),
      heading: rider == null || rider.totalDeliveries == 0
          ? null
          : r.earnedInAll(AppFormat.money(context, rider.totalEarnings),
              rider.totalDeliveries),
      empty: (Icons.payments_outlined, r.noEarningsTitle, r.noEarningsBody),
      row: (e) => MoneyRow(
        title: r.orderLabel(AppFormat.orderCode(e.orderId)),
        subtitle: AppFormat.dateTime(context, e.createdAt),
        amount: AppFormat.money(context, e.amount),
        state: e.isPaid ? r.paid : r.pending,
        stateColor: e.isPaid ? context.palette.brand : null,
      ),
    );
  }

  Widget _cash(BuildContext context) {
    final p = context.palette;
    final r = context.s.rider;
    final id = widget.riderId;
    return _list<CashEntry>(
      ref.watch(riderCashLedgerProvider(id)),
      onRetry: () => ref.invalidate(riderCashLedgerProvider(id)),
      empty: (Icons.payments_outlined, r.noLedgerTitle, r.noLedgerBody),
      row: (e) {
        final note = e.note?.trim() ?? '';
        final about = e.isCollected && e.orderId != null
            ? r.orderLabel(AppFormat.orderCode(e.orderId!))
            : note;
        final (state, color) = switch (e.status) {
          CashEntryStatus.confirmed => (r.statusConfirmed, p.brand),
          CashEntryStatus.pending => (r.pending, p.accentText),
          CashEntryStatus.rejected => (r.statusRejected, p.error),
        };
        return MoneyRow(
          title: e.isCollected ? r.entryCollected : r.entrySettlement,
          subtitle: [
            if (about.isNotEmpty) about,
            AppFormat.dateTime(context, e.createdAt),
          ].join(' · '),
          amount: '${e.isCollected ? '+' : '−'}'
              '${AppFormat.money(context, e.amount)}',
          state: e.isCollected ? null : state,
          stateColor: color,
          crossedOut: e.status == CashEntryStatus.rejected,
        );
      },
    );
  }

  Widget _list<T>(
    AsyncValue<List<T>> rows, {
    required VoidCallback onRetry,
    required (IconData, String, String) empty,
    required Widget Function(T) row,
    String? heading,
  }) {
    const padding = EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
        AppSpacing.md, AppSpacing.screenHorizontal, AppSpacing.xl);
    Widget single(Widget child) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: [if (heading != null) _Heading(heading), child]);

    return rows.when(
      skipLoadingOnReload: true,
      loading: () => single(const RiderSkeleton(heights: [56, 56, 56, 56])),
      error: (e, _) => single(AppErrorState(error: e, onRetry: onRetry)),
      data: (list) => list.isEmpty
          ? single(AppEmptyState(
              compact: true,
              icon: empty.$1,
              title: empty.$2,
              subtitle: empty.$3))
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding,
              itemCount: list.length + (heading == null ? 0 : 1),
              separatorBuilder: (_, i) => i == 0 && heading != null
                  ? const SizedBox()
                  : Divider(height: 1, color: context.palette.border),
              itemBuilder: (_, i) {
                if (heading == null) return row(list[i]);
                return i == 0 ? _Heading(heading) : row(list[i - 1]);
              },
            ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text(label, style: context.text.h3),
      );
}
