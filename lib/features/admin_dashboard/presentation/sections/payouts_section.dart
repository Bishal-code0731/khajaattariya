import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../payouts/application/payouts_providers.dart';
import '../../../payouts/domain/payout_models.dart';
import '../../application/admin_queries.dart';
import '../widgets/admin_busy.dart';
import '../widgets/admin_filter_bar.dart';
import '../widgets/admin_list.dart';
import '../widgets/admin_tag.dart';

enum _PayoutTab { restaurants, riders, statements }

class PayoutsSection extends ConsumerStatefulWidget {
  const PayoutsSection({super.key});

  @override
  ConsumerState<PayoutsSection> createState() => _PayoutsSectionState();
}

class _PayoutsSectionState extends ConsumerState<PayoutsSection> {
  _PayoutTab _tab = _PayoutTab.restaurants;

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final restaurants = ref.watch(unsettledRestaurantsProvider);
    final riders = ref.watch(unpaidRidersProvider);
    final statements = ref.watch(restaurantPayoutsProvider(null));

    final header = Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: AdminFilterBar<_PayoutTab>(
        selected: _tab,
        onSelected: (v) => setState(() => _tab = v),
        options: [
          AdminFilterOption(_PayoutTab.restaurants, s.tabRestaurants,
              count: restaurants.valueOrNull?.length),
          AdminFilterOption(_PayoutTab.riders, s.tabRiders,
              count: riders.valueOrNull?.length),
          AdminFilterOption(_PayoutTab.statements, s.tabStatements,
              count: statements.valueOrNull?.where((p) => !p.isPaid).length),
        ],
      ),
    );

    return switch (_tab) {
      _PayoutTab.restaurants => AdminAsyncList<UnsettledRestaurant>(
          value: restaurants,
          header: header,
          onRefresh: () => ref.refresh(unsettledRestaurantsProvider.future),
          empty: AppEmptyState(
              icon: Icons.storefront_outlined,
              title: s.nothingToSettle,
              subtitle: s.nothingToSettleHint,
              compact: true),
          itemBuilder: (_, r) =>
              _UnsettledRow(key: ValueKey(r.restaurantId), item: r),
        ),
      _PayoutTab.riders => AdminAsyncList<UnpaidRider>(
          value: riders,
          header: header,
          onRefresh: () => ref.refresh(unpaidRidersProvider.future),
          empty: AppEmptyState(
              icon: Icons.two_wheeler_outlined,
              title: s.noUnpaidRiders,
              subtitle: s.noUnpaidRidersHint,
              compact: true),
          itemBuilder: (_, r) => _RiderRow(key: ValueKey(r.riderId), item: r),
        ),
      _PayoutTab.statements => AdminAsyncList<RestaurantPayout>(
          value: statements,
          header: header,
          onRefresh: () => ref.refresh(restaurantPayoutsProvider(null).future),
          empty: AppEmptyState(
              icon: Icons.receipt_outlined,
              title: s.noPayouts,
              subtitle: s.noPayoutsHint,
              compact: true),
          itemBuilder: (_, p) => _StatementRow(key: ValueKey(p.id), item: p),
        ),
    };
  }
}

Future<String?> _askReference(BuildContext context, String title) async {
  final s = context.s.ops;
  final controller = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: AppTextField(
        label: s.payReferenceLabel,
        hint: s.payReferenceHint,
        controller: controller,
        maxLength: 100,
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.s.common.cancel)),
        FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.markPaid)),
      ],
    ),
  );
  final value = controller.text.trim();
  controller.dispose();
  return ok == true ? value : null;
}

class _UnsettledRow extends ConsumerStatefulWidget {
  const _UnsettledRow({super.key, required this.item});
  final UnsettledRestaurant item;

  @override
  ConsumerState<_UnsettledRow> createState() => _UnsettledRowState();
}

class _UnsettledRowState extends ConsumerState<_UnsettledRow> with AdminBusy {
  Future<void> _create() async {
    final s = context.s.ops;
    final net = AppFormat.money(context, widget.item.summary.netAmount);
    final ok = await AppDialog.confirm(context,
        title: s.createStatementTitle(widget.item.name),
        message: s.createStatementBody(net),
        confirmLabel: s.createStatement,
        icon: Icons.receipt_long_outlined);
    if (!ok || !mounted) return;
    await runAction('create', () async {
      await ref
          .read(payoutsRepositoryProvider)
          .createRestaurantPayout(widget.item.restaurantId);
      ref
        ..invalidate(unsettledRestaurantsProvider)
        ..invalidate(restaurantPayoutsProvider(null))
        ..invalidate(adminAuditProvider);
    }, success: s.statementCreated);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final sum = widget.item.summary;
    return AdminRow(
      leading: AdminAvatar(name: widget.item.name),
      title: widget.item.name,
      trailing: Text(AppFormat.money(context, sum.netAmount),
          style: context.text.price),
      lines: [
        s.ordersCount(sum.ordersCount),
        '${s.grossSales} ${AppFormat.money(context, sum.grossSales)} · '
            '${s.commissionPlain} ${AppFormat.money(context, sum.commission)}',
      ],
      actions: [
        AppButton(
          label: s.createStatement,
          leadingIcon: Icons.receipt_long_outlined,
          size: AppButtonSize.small,
          expand: false,
          isLoading: busy == 'create',
          onPressed: isBusy ? null : _create,
        ),
      ],
    );
  }
}

class _RiderRow extends ConsumerStatefulWidget {
  const _RiderRow({super.key, required this.item});
  final UnpaidRider item;

  @override
  ConsumerState<_RiderRow> createState() => _RiderRowState();
}

class _RiderRowState extends ConsumerState<_RiderRow> with AdminBusy {
  Future<void> _pay() async {
    final s = context.s.ops;
    final reference = await _askReference(
        context,
        s.payRiderTitle(
            widget.item.name, AppFormat.money(context, widget.item.amount)));
    if (reference == null || !mounted) return;
    await runAction('pay', () async {
      await ref
          .read(payoutsRepositoryProvider)
          .payRider(widget.item.riderId, reference.isEmpty ? null : reference);
      ref
        ..invalidate(unpaidRidersProvider)
        ..invalidate(adminAuditProvider);
    }, success: s.markedPaid);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final r = widget.item;
    return AdminRow(
      leading: AdminAvatar(name: r.name),
      title: r.name.isEmpty ? s.roleRider : r.name,
      trailing:
          Text(AppFormat.money(context, r.amount), style: context.text.price),
      lines: [
        [s.deliveriesCount(r.deliveries), if (r.phone != null) r.phone!]
            .join(' · '),
      ],
      actions: [
        AppButton(
          label: s.payRider,
          leadingIcon: Icons.payments_outlined,
          size: AppButtonSize.small,
          expand: false,
          isLoading: busy == 'pay',
          onPressed: isBusy ? null : _pay,
        ),
      ],
    );
  }
}

class _StatementRow extends ConsumerStatefulWidget {
  const _StatementRow({super.key, required this.item});
  final RestaurantPayout item;

  @override
  ConsumerState<_StatementRow> createState() => _StatementRowState();
}

class _StatementRowState extends ConsumerState<_StatementRow> with AdminBusy {
  Future<void> _markPaid() async {
    final s = context.s.ops;
    final p = widget.item;
    final reference = await _askReference(
        context, '${s.markPaid} · ${AppFormat.money(context, p.netAmount)}');
    if (reference == null || !mounted) return;
    await runAction('pay', () async {
      await ref
          .read(payoutsRepositoryProvider)
          .markRestaurantPayoutPaid(p.id, reference.isEmpty ? null : reference);
      ref
        ..invalidate(restaurantPayoutsProvider(null))
        ..invalidate(adminAuditProvider);
    }, success: s.markedPaid);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final p = widget.item;
    return AdminRow(
      title: p.restaurantName ?? s.roleRestaurant,
      trailing: Text(AppFormat.money(context, p.netAmount),
          style: context.text.price),
      lines: [
        [
          AppFormat.date(context, p.createdAt),
          s.ordersCount(p.ordersCount),
          '${s.commissionPlain} ${AppFormat.money(context, p.commission)}',
          if (p.reference != null) s.reference(p.reference!),
        ].join(' · '),
      ],
      tags: [
        p.isPaid
            ? AdminTag(
                label: s.statusPaid,
                icon: Icons.check_circle_rounded,
                tone: AdminTone.success)
            : AdminTag(
                label: s.statusPending,
                icon: Icons.schedule_rounded,
                tone: AdminTone.warning),
      ],
      actions: p.isPaid
          ? const []
          : [
              AppButton(
                label: s.markPaid,
                leadingIcon: Icons.check_rounded,
                size: AppButtonSize.small,
                expand: false,
                isLoading: busy == 'pay',
                onPressed: isBusy ? null : _markPaid,
              ),
            ],
    );
  }
}
