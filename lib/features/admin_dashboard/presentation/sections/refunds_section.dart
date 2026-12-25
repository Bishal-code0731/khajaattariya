import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_prompt_dialog.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../auth/presentation/biometric_actions.dart';
import '../../application/admin_actions.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_busy.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';

/// Refunds to decide, then those to send back, then the finished ones.
class RefundsSection extends ConsumerWidget {
  const RefundsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    return AdminPageList<List<AdminRefund>>(
      value: ref.watch(adminRefundsProvider),
      onRefresh: () => ref.refresh(adminRefundsProvider.future),
      rows: (all) {
        List<AdminRefund> oldestFirst(String status) =>
            all.where((r) => r.status == status).toList()
              ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        final open = [...oldestFirst('pending'), ...oldestFirst('approved')];
        final finished = all
            .where((r) => r.status != 'pending' && r.status != 'approved')
            .toList();
        if (all.isEmpty) {
          return [
            AppEmptyState(
                icon: Icons.currency_exchange_rounded,
                title: s.refundsEmpty,
                subtitle: s.refundsEmptyHint,
                compact: true),
          ];
        }
        return [
          if (open.isEmpty) AdminLine(s.noRefundsWaiting),
          ...withLines([
            for (final r in open) _OpenRefund(key: ValueKey(r.id), refund: r),
          ]),
          if (finished.isNotEmpty) AdminHeading(s.finished),
          ...withLines([
            for (final r in finished)
              AdminRow(
                key: ValueKey(r.id),
                title: r.customerName ?? s.unknown,
                strong: false,
                amount: AppFormat.money(context, r.amount),
                lines: [
                  r.status == 'processed'
                      ? s.sentBack(AppFormat.dayMonth(
                          context, r.processedAt ?? r.createdAt))
                      : s.saidNoAsked(AppFormat.dayMonth(context, r.createdAt)),
                ],
                onTap: _opener(context, r),
              ),
          ]),
        ];
      },
    );
  }
}

VoidCallback? _opener(BuildContext context, AdminRefund r) => r.orderId == null
    ? null
    : () => context.pushOnce('${RouteNames.orderDetail}/${r.orderId}');

class _OpenRefund extends ConsumerStatefulWidget {
  const _OpenRefund({super.key, required this.refund});
  final AdminRefund refund;

  @override
  ConsumerState<_OpenRefund> createState() => _OpenRefundState();
}

class _OpenRefundState extends ConsumerState<_OpenRefund> with AdminBusy {
  Future<void> _approve() async {
    final s = context.s.admin;
    final ops = context.s.ops;
    final max = widget.refund.orderTotal ?? widget.refund.amount;
    final text = await showAppPromptDialog(
      context,
      title:
          s.approveRefundTitle(AppFormat.money(context, widget.refund.amount)),
      message: s.approveRefundMessage,
      label: ops.refundAmountLabel,
      initialValue: editableAmount(widget.refund.amount),
      confirmLabel: s.approve,
      icon: Icons.currency_exchange_rounded,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (v) {
        final n = double.tryParse((v ?? '').trim());
        return n == null || n < 1 || n > max
            ? ops.refundAmountRange(AppFormat.money(context, max))
            : null;
      },
    );
    final picked = text == null ? null : double.tryParse(text);
    if (picked == null || !mounted) return;
    if (!await confirmIdentity(context, ref) || !mounted) return;
    await runAction(
        'approve',
        () => ref.read(adminActionsProvider).decideRefund(widget.refund.id,
            approve: true,
            amount: picked == widget.refund.amount ? null : picked),
        success: s.refundApproved);
  }

  Future<void> _reject() async {
    final s = context.s.admin;
    final ok = await AppDialog.confirm(
      context,
      title:
          s.rejectRefundTitle(AppFormat.money(context, widget.refund.amount)),
      message: s.rejectRefundMessage,
      confirmLabel: s.reject,
      destructive: true,
      icon: Icons.block_rounded,
    );
    if (!ok || !mounted) return;
    await runAction(
        'reject',
        () => ref
            .read(adminActionsProvider)
            .decideRefund(widget.refund.id, approve: false),
        success: s.refundRejected);
  }

  Future<void> _markSent() async {
    final s = context.s.ops;
    final ok = await AppDialog.confirm(context,
        title:
            s.markRefundedTitle(AppFormat.money(context, widget.refund.amount)),
        message: s.markRefundedBody,
        confirmLabel: context.s.admin.sentItBack,
        icon: Icons.task_alt_rounded);
    if (!ok || !mounted) return;
    if (!await confirmIdentity(context, ref) || !mounted) return;
    await runAction(
        'sent',
        () => ref
            .read(adminActionsProvider)
            .markRefundProcessed(widget.refund.id),
        success: s.refundMarkedDone);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final r = widget.refund;
    final approved = r.status == 'approved';
    final reason = r.reason?.trim() ?? '';
    return AdminRow(
      title: r.customerName ?? s.unknown,
      amount: AppFormat.money(context, r.amount),
      lines: [
        reason.isEmpty ? s.noReason : reason,
        if (approved) s.approvedSendBack,
        [
          if (r.orderTotal != null)
            s.ofAmount(AppFormat.money(context, r.orderTotal!)),
          AppFormat.timeAgo(context, r.createdAt),
        ].join(', '),
      ],
      link: r.orderId == null
          ? null
          : s.refundOrder(AppFormat.orderCode(r.orderId!)),
      onTap: _opener(context, r),
      actions: approved
          ? AdminDecision(
              yes: AppButton(
                label: s.sentItBack,
                size: AppButtonSize.medium,
                isLoading: busy == 'sent',
                onPressed: isBusy ? null : _markSent,
              ),
            )
          : AdminDecision(
              no: AppButton(
                label: s.reject,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.medium,
                isLoading: busy == 'reject',
                onPressed: isBusy ? null : _reject,
              ),
              yes: AppButton(
                label: s.approve,
                size: AppButtonSize.medium,
                isLoading: busy == 'approve',
                onPressed: isBusy ? null : _approve,
              ),
            ),
    );
  }
}
