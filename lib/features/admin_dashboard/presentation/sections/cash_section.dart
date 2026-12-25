import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../auth/presentation/biometric_actions.dart';
import '../../application/admin_actions.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_busy.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';

/// Cash that riders handed in: count it and confirm, or say no.
class CashSection extends ConsumerWidget {
  const CashSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    final cash = ref.watch(adminRiderCashProvider);
    final held = cash.valueOrNull;
    return AdminPageList<List<AdminSettlement>>(
      value: held == null && cash.hasError
          ? AsyncError(cash.error!, cash.stackTrace ?? StackTrace.empty)
          : ref.watch(adminSettlementsProvider),
      onRefresh: () {
        ref.invalidate(adminRiderCashProvider);
        return ref.refresh(adminSettlementsProvider.future);
      },
      rows: (all) {
        final open = all.where((e) => e.status == 'pending').toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        final finished = all.where((e) => e.status != 'pending').toList();
        if (all.isEmpty) {
          return [
            AppEmptyState(
                icon: Icons.payments_outlined,
                title: s.settlementsEmpty,
                subtitle: s.settlementsEmptyHint,
                compact: true),
          ];
        }
        final total = open.fold<double>(0, (sum, e) => sum + e.amount);
        return [
          if (open.isEmpty) AdminLine(s.noCashWaiting),
          if (open.length > 1)
            AdminLine(s.cashTogether(AppFormat.money(context, total))),
          ...withLines([
            for (final e in open)
              _HandedIn(
                  key: ValueKey(e.id),
                  entry: e,
                  cashInHand: held == null ? null : held[e.riderId] ?? 0),
          ]),
          if (finished.isNotEmpty) AdminHeading(s.finished),
          ...withLines([
            for (final e in finished) _done(context, e),
          ]),
        ];
      },
    );
  }

  Widget _done(BuildContext context, AdminSettlement e) {
    final s = context.s.admin;
    final date = AppFormat.dayMonth(context, e.confirmedAt ?? e.createdAt);
    return AdminRow(
      key: ValueKey(e.id),
      title: e.riderName ?? s.unknown,
      strong: false,
      amount: AppFormat.money(context, e.amount),
      lines: [
        e.status == 'confirmed' ? s.cashReceived(date) : s.cashRefused(date),
        e.note ?? '',
      ],
    );
  }
}

class _HandedIn extends ConsumerStatefulWidget {
  const _HandedIn({super.key, required this.entry, required this.cashInHand});
  final AdminSettlement entry;

  /// Null while it loads: nothing can be confirmed until it is known.
  final double? cashInHand;

  @override
  ConsumerState<_HandedIn> createState() => _HandedInState();
}

class _HandedInState extends ConsumerState<_HandedIn> with AdminBusy {
  Future<void> _decide(bool confirm) async {
    final s = context.s.admin;
    final e = widget.entry;
    final amount = AppFormat.money(context, e.amount);
    final name = e.riderName ?? s.unknown;
    final ok = await AppDialog.confirm(
      context,
      title: confirm
          ? s.confirmSettlementTitle(amount, name)
          : s.rejectSettlementTitle(amount, name),
      message: confirm ? s.confirmSettlementMessage : s.rejectSettlementMessage,
      confirmLabel: confirm ? s.confirmReceived : s.reject,
      destructive: !confirm,
      icon: confirm ? Icons.payments_rounded : Icons.block_rounded,
    );
    if (!ok || !mounted) return;
    if (confirm && (!await confirmIdentity(context, ref) || !mounted)) return;
    await runAction(
        confirm ? 'confirm' : 'reject',
        () => ref
            .read(adminActionsProvider)
            .decideSettlement(e.id, confirm: confirm),
        success: confirm ? s.settlementConfirmed : s.settlementRejected);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final e = widget.entry;
    final held = widget.cashInHand;
    final tooHigh = held != null && e.amount > held;
    return AdminRow(
      title: e.riderName ?? s.unknown,
      amount: AppFormat.money(context, e.amount),
      lines: [
        [
          if (e.riderPhone?.isNotEmpty == true) AppFormat.phone(e.riderPhone!),
          if (held != null) s.nowHolds(AppFormat.money(context, held)),
        ].join(' · '),
        AppFormat.timeAgo(context, e.createdAt),
        e.note ?? '',
      ],
      problem: tooHigh ? s.settlementTooHigh : null,
      actions: AdminDecision(
        no: AppButton(
          label: s.reject,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.medium,
          isLoading: busy == 'reject',
          onPressed: isBusy ? null : () => _decide(false),
        ),
        yes: AppButton(
          label: s.confirmReceived,
          size: AppButtonSize.medium,
          isLoading: busy == 'confirm',
          onPressed:
              isBusy || held == null || tooHigh ? null : () => _decide(true),
        ),
      ),
    );
  }
}
