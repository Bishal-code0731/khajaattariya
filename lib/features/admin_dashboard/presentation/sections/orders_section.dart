import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../../shared/widgets/text_tabs.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../rider/application/rider_provider.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_order_row.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';

class AdminOrderSearch extends StatelessWidget {
  const AdminOrderSearch(this.controller, {super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) => AppSearchField(
          hint: context.s.admin.searchOrders,
          controller: controller,
          onClear: controller.text.isEmpty ? null : controller.clear,
        ),
      );
}

/// Running, delivered and cancelled orders. A search looks through all of
/// them.
class OrdersSection extends ConsumerStatefulWidget {
  const OrdersSection({
    super.key,
    required this.search,
    required this.onRiders,
    this.showSearch = true,
  });

  final TextEditingController search;
  final VoidCallback onRiders;

  /// False on a wide screen, where the search is beside the page title.
  final bool showSearch;

  @override
  ConsumerState<OrdersSection> createState() => _OrdersSectionState();
}

class _OrdersSectionState extends ConsumerState<OrdersSection> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final async = ref.watch(adminOrdersProvider);
    final running = runningFirstLate(async.valueOrNull ?? const []);
    return ListenableBuilder(
      listenable: widget.search,
      builder: (context, _) {
        final query = widget.search.text.replaceAll('#', '').trim();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
                    AppSpacing.xs, AppSpacing.screenHorizontal, AppSpacing.xs),
                child: AdminOrderSearch(widget.search),
              ),
            if (query.isEmpty)
              TextTabs(
                tabs: [
                  TextTab(s.running, count: running.length),
                  TextTab(s.deliveredTab),
                  TextTab(s.cancelledTab),
                ],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            Expanded(
              child: AdminPageList<List<AdminOrder>>(
                key: ValueKey(query.isEmpty ? _tab : -1),
                value: async,
                onRefresh: () => ref.refresh(adminOrdersProvider.future),
                rows: (all) => query.isEmpty
                    ? _tabRows(all, running)
                    : _found(all, query.toUpperCase()),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _found(List<AdminOrder> all, String code) {
    final s = context.s.admin;
    final found = all.where((o) => AppFormat.orderCode(o.id).contains(code));
    if (found.isEmpty) {
      return [
        AppEmptyState(
            icon: Icons.search_off_rounded,
            title: s.noResults,
            subtitle: s.latestOrdersOnly,
            compact: true),
      ];
    }
    return withLines([
      for (final o in found)
        AdminOrderRow(o, key: ValueKey(o.id), showCode: true),
    ]);
  }

  List<Widget> _tabRows(List<AdminOrder> all, List<AdminOrder> running) {
    final s = context.s.admin;
    final (orders, empty) = switch (_tab) {
      0 => (running, s.noOrdersNow),
      1 => (
          all.where((o) => o.step == OrderStatus.delivered).toList(),
          s.noDelivered
        ),
      _ => (
          all.where((o) => o.step == OrderStatus.cancelled).toList(),
          s.noCancelled
        ),
    };
    final now = DateTime.now();
    final noRider =
        running.where((o) => o.needsRider && o.isLateAt(now)).toList();
    return [
      if (orders.isEmpty)
        AppEmptyState(
          icon: Icons.receipt_long_outlined,
          title: empty,
          subtitle: all.isEmpty ? s.ordersEmptyHint : null,
          compact: true,
        ),
      ...withLines(
          [for (final o in orders) AdminOrderRow(o, key: ValueKey(o.id))]),
      if (_tab == 0 && noRider.isNotEmpty)
        _NoRider(orders: noRider, onRiders: widget.onRiders),
      if (_tab != 0 && orders.isNotEmpty && all.length >= 100)
        AdminLine(s.latestOrdersOnly),
    ];
  }
}

/// Orders that stay without a rider, and how many riders could take them.
class _NoRider extends ConsumerWidget {
  const _NoRider({required this.orders, required this.onRiders});

  final List<AdminOrder> orders;
  final VoidCallback onRiders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    final riders = ref.watch(allRidersProvider).valueOrNull;
    final radius = BorderRadius.circular(AppSpacing.radiusLg);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
          AppSpacing.md, AppSpacing.screenHorizontal, 0),
      child: Material(
        color: context.palette.accentSoft,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onRiders,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    s.waitingForRider(orders.length,
                        AppFormat.waited(context, orders.first.createdAt)),
                    style: context.text.h3),
                if (riders != null)
                  Text(
                      s.ridersOnlineNow(riders
                          .where((r) => r.isApproved && r.isOnline)
                          .length),
                      style: context.text.body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
