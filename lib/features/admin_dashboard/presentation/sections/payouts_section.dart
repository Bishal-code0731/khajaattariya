import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_prompt_dialog.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../auth/presentation/biometric_actions.dart';
import '../../../payouts/application/payouts_providers.dart';
import '../../../payouts/domain/payout_models.dart';
import '../../application/admin_queries.dart';
import '../widgets/admin_busy.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';

typedef _Payouts = ({
  List<UnsettledRestaurant> unsettled,
  List<UnpaidRider> riders,
  List<RestaurantPayout> statements,
});

/// Restaurants and riders to pay, then the paid statements.
class PayoutsSection extends ConsumerWidget {
  const PayoutsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    final ops = context.s.ops;
    final unsettled = ref.watch(unsettledRestaurantsProvider);
    final riders = ref.watch(unpaidRidersProvider);
    final statements = ref.watch(restaurantPayoutsProvider(null));
    final parts = [unsettled, riders, statements];
    final failed = parts.where((v) => v.hasError && !v.hasValue).firstOrNull;
    final AsyncValue<_Payouts> value = failed != null
        ? AsyncError(failed.error!, failed.stackTrace ?? StackTrace.empty)
        : parts.every((v) => v.hasValue)
            ? AsyncData((
                unsettled: unsettled.requireValue,
                riders: riders.requireValue,
                statements: statements.requireValue,
              ))
            : const AsyncLoading();

    return AdminPageList<_Payouts>(
      value: value,
      onRefresh: () => Future.wait<Object?>([
        ref.refresh(unsettledRestaurantsProvider.future),
        ref.refresh(unpaidRidersProvider.future),
        ref.refresh(restaurantPayoutsProvider(null).future),
      ]),
      rows: (data) {
        final toPay = data.statements.where((p) => !p.isPaid).toList();
        final paid = data.statements.where((p) => p.isPaid).toList();
        final restaurants = toPay.length + data.unsettled.length;
        return [
          if (restaurants + data.riders.length == 0)
            AppEmptyState(
                icon: Icons.task_alt_rounded,
                title: ops.nothingToSettle,
                subtitle: ops.nothingToSettleHint,
                compact: true),
          if (restaurants > 0) AdminHeading(s.payRestaurants, first: true),
          ...withLines([
            for (final p in toPay) _ToPay(key: ValueKey(p.id), item: p),
            for (final r in data.unsettled)
              _Unsettled(key: ValueKey(r.restaurantId), item: r),
          ]),
          if (data.riders.isNotEmpty)
            AdminHeading(s.payRiders, first: restaurants == 0),
          ...withLines([
            for (final r in data.riders)
              _Rider(key: ValueKey(r.riderId), item: r),
          ]),
          if (paid.isNotEmpty) AdminHeading(s.finished),
          ...withLines([
            for (final p in paid)
              AdminRow(
                key: ValueKey(p.id),
                title: p.restaurantName ?? ops.roleRestaurant,
                strong: false,
                amount: AppFormat.money(context, p.netAmount),
                lines: [
                  [
                    s.paidOn(
                        AppFormat.dayMonth(context, p.paidAt ?? p.createdAt)),
                    ops.ordersCount(p.ordersCount),
                    if (p.reference != null) ops.reference(p.reference!),
                  ].join('. '),
                ],
              ),
          ]),
        ];
      },
    );
  }
}

Future<String?> _askReference(BuildContext context, String title) {
  final s = context.s.ops;
  return showAppPromptDialog(
    context,
    title: title,
    label: s.payReferenceLabel,
    hint: s.payReferenceHint,
    confirmLabel: s.markPaid,
    maxLength: 100,
    icon: Icons.payments_outlined,
    validator:
        context.validators.text(s.payReferenceLabel, max: 100, optional: true),
  );
}

List<String> _sums(BuildContext context, int orders, double commission) {
  final s = context.s.ops;
  return [
    s.ordersCount(orders),
    '${s.commissionPlain} ${AppFormat.money(context, commission)}',
  ];
}

class _Unsettled extends ConsumerStatefulWidget {
  const _Unsettled({super.key, required this.item});
  final UnsettledRestaurant item;

  @override
  ConsumerState<_Unsettled> createState() => _UnsettledState();
}

class _UnsettledState extends ConsumerState<_Unsettled> with AdminBusy {
  Future<void> _create() async {
    final s = context.s.ops;
    final net = AppFormat.money(context, widget.item.summary.netAmount);
    final ok = await AppDialog.confirm(context,
        title: s.createStatementTitle(widget.item.name),
        message: s.createStatementBody(net),
        confirmLabel: s.createStatement,
        icon: Icons.receipt_long_outlined);
    if (!ok || !mounted) return;
    if (!await confirmIdentity(context, ref) || !mounted) return;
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
      title: widget.item.name,
      amount: AppFormat.money(context, sum.netAmount),
      lines: [
        s.ordersCount(sum.ordersCount),
        '${s.grossSales} ${AppFormat.money(context, sum.grossSales)}. '
            '${s.commissionPlain} ${AppFormat.money(context, sum.commission)}',
      ],
      actions: AdminDecision(
        yes: AppButton(
          label: s.createStatement,
          variant: AppButtonVariant.tonal,
          size: AppButtonSize.medium,
          isLoading: busy == 'create',
          onPressed: isBusy ? null : _create,
        ),
      ),
    );
  }
}

class _ToPay extends ConsumerStatefulWidget {
  const _ToPay({super.key, required this.item});
  final RestaurantPayout item;

  @override
  ConsumerState<_ToPay> createState() => _ToPayState();
}

class _ToPayState extends ConsumerState<_ToPay> with AdminBusy {
  Future<void> _markPaid() async {
    final s = context.s.ops;
    final p = widget.item;
    final reference = await _askReference(
        context, '${s.markPaid} · ${AppFormat.money(context, p.netAmount)}');
    if (reference == null || !mounted) return;
    if (!await confirmIdentity(context, ref) || !mounted) return;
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
      amount: AppFormat.money(context, p.netAmount),
      lines: [
        _sums(context, p.ordersCount, p.commission).join('. '),
        AppFormat.date(context, p.createdAt),
      ],
      actions: AdminDecision(
        yes: AppButton(
          label: s.markPaid,
          size: AppButtonSize.medium,
          isLoading: busy == 'pay',
          onPressed: isBusy ? null : _markPaid,
        ),
      ),
    );
  }
}

class _Rider extends ConsumerStatefulWidget {
  const _Rider({super.key, required this.item});
  final UnpaidRider item;

  @override
  ConsumerState<_Rider> createState() => _RiderState();
}

class _RiderState extends ConsumerState<_Rider> with AdminBusy {
  Future<void> _pay() async {
    final s = context.s.ops;
    final reference = await _askReference(
        context,
        s.payRiderTitle(
            widget.item.name, AppFormat.money(context, widget.item.amount)));
    if (reference == null || !mounted) return;
    if (!await confirmIdentity(context, ref) || !mounted) return;
    await runAction('pay', () async {
      await ref.read(payoutsRepositoryProvider).payRider(
          widget.item.riderId, reference.isEmpty ? null : reference,
          expectedAmount: widget.item.amount);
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
      title: r.name.isEmpty ? s.roleRider : r.name,
      amount: AppFormat.money(context, r.amount),
      lines: [
        [
          s.deliveriesCount(r.deliveries),
          if (r.phone?.isNotEmpty == true) AppFormat.phone(r.phone!),
        ].join(' · '),
      ],
      actions: AdminDecision(
        yes: AppButton(
          label: s.payRider,
          size: AppButtonSize.medium,
          isLoading: busy == 'pay',
          onPressed: isBusy ? null : _pay,
        ),
      ),
    );
  }
}
