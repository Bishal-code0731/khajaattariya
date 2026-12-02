import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/l10n/strings/admin_strings.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../application/admin_actions.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_busy.dart';
import '../widgets/admin_filter_bar.dart';
import '../widgets/admin_list.dart';
import '../widgets/admin_tag.dart';

(String, IconData, AdminTone) refundStatusStyle(
        AdminStrings s, String status) =>
    switch (status) {
      'approved' => (s.approved, Icons.check_circle_rounded, AdminTone.success),
      'processed' => (
          s.refundProcessed,
          Icons.task_alt_rounded,
          AdminTone.success
        ),
      'rejected' => (s.rejected, Icons.block_rounded, AdminTone.error),
      _ => (s.pending, Icons.schedule_rounded, AdminTone.warning),
    };

class RefundsSection extends ConsumerStatefulWidget {
  const RefundsSection({super.key});

  @override
  ConsumerState<RefundsSection> createState() => _RefundsSectionState();
}

class _RefundsSectionState extends ConsumerState<RefundsSection> {
  bool _pending = true;

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final async = ref.watch(adminRefundsProvider);
    final all = async.valueOrNull ?? const <AdminRefund>[];
    bool open(AdminRefund r) => r.status == 'pending' || r.status == 'approved';
    final pendingCount = all.where(open).length;

    return AdminAsyncList<AdminRefund>(
      value: async.whenData((list) {
        final items = list.where((r) => open(r) == _pending).toList();
        if (_pending) items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        return items;
      }),
      onRefresh: () => ref.refresh(adminRefundsProvider.future),
      header: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: AdminFilterBar<bool>(
          selected: _pending,
          onSelected: (v) => setState(() => _pending = v),
          options: [
            AdminFilterOption(true, s.pending, count: pendingCount),
            AdminFilterOption(false, s.handled,
                count: all.length - pendingCount),
          ],
        ),
      ),
      empty: AppEmptyState(
        icon: Icons.currency_exchange_rounded,
        title: s.refundsEmpty,
        subtitle: _pending ? s.refundsEmptyHint : null,
        compact: true,
      ),
      itemBuilder: (context, r) => _RefundRow(key: ValueKey(r.id), refund: r),
    );
  }
}

class _RefundRow extends ConsumerStatefulWidget {
  const _RefundRow({super.key, required this.refund});
  final AdminRefund refund;

  @override
  ConsumerState<_RefundRow> createState() => _RefundRowState();
}

class _RefundRowState extends ConsumerState<_RefundRow> with AdminBusy {
  Future<void> _approve() async {
    final s = context.s.admin;
    final ops = context.s.ops;
    final max = widget.refund.orderTotal ?? widget.refund.amount;
    final controller =
        TextEditingController(text: widget.refund.amount.toStringAsFixed(0));
    final formKey = GlobalKey<FormState>();
    final picked = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.approveRefundTitle(
            AppFormat.money(context, widget.refund.amount))),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(s.approveRefundMessage),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: ops.refundAmountLabel,
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final n = double.tryParse((v ?? '').trim());
                return n == null || n < 1 || n > max
                    ? ops.refundAmountRange(AppFormat.money(context, max))
                    : null;
              },
            ),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(ctx.s.common.cancel)),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.of(ctx).pop(double.parse(controller.text.trim()));
            },
            child: Text(s.approve),
          ),
        ],
      ),
    );
    controller.dispose();
    if (picked == null || !mounted) return;
    await runAction(
        'approve',
        () => ref.read(adminActionsProvider).decideRefund(widget.refund.id,
            approve: true,
            amount: picked == widget.refund.amount ? null : picked),
        success: s.refundApproved);
  }

  Future<void> _decide(bool approve) async {
    if (approve) return _approve();
    final s = context.s.admin;
    final amount = AppFormat.money(context, widget.refund.amount);
    final ok = await AppDialog.confirm(
      context,
      title:
          approve ? s.approveRefundTitle(amount) : s.rejectRefundTitle(amount),
      message: approve ? s.approveRefundMessage : s.rejectRefundMessage,
      confirmLabel: approve ? s.approve : s.reject,
      destructive: !approve,
      icon: approve ? Icons.currency_exchange_rounded : Icons.block_rounded,
    );
    if (!ok || !mounted) return;
    await runAction(
        approve ? 'approve' : 'reject',
        () => ref
            .read(adminActionsProvider)
            .decideRefund(widget.refund.id, approve: approve),
        success: approve ? s.refundApproved : s.refundRejected);
  }

  Future<void> _markSent() async {
    final s = context.s.ops;
    final amount = AppFormat.money(context, widget.refund.amount);
    final ok = await AppDialog.confirm(context,
        title: s.markRefundedTitle(amount),
        message: s.markRefundedBody,
        confirmLabel: s.markRefunded,
        icon: Icons.task_alt_rounded);
    if (!ok || !mounted) return;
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
    final p = context.palette;
    final r = widget.refund;
    final (label, icon, tone) = refundStatusStyle(s, r.status);
    return AdminRow(
      title: r.customerName ?? s.unknown,
      trailing:
          Text(AppFormat.money(context, r.amount), style: context.text.price),
      lines: [
        r.reason?.trim().isNotEmpty == true ? s.reason(r.reason!) : s.noReason,
        [
          if (r.orderTotal != null)
            s.orderTotal(AppFormat.money(context, r.orderTotal!)),
          AppFormat.timeAgo(context, r.createdAt),
        ].join(' · '),
      ],
      tags: [AdminTag(label: label, icon: icon, tone: tone)],
      below: r.orderId == null
          ? null
          : Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: '${s.openOrder} ${AppFormat.orderCode(r.orderId!)}',
                leadingIcon: Icons.receipt_long_outlined,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                expand: false,
                onPressed: () =>
                    context.pushOnce('${RouteNames.orderDetail}/${r.orderId}'),
              ),
            ),
      actions: r.status == 'approved'
          ? [
              AppButton(
                label: context.s.ops.markRefunded,
                leadingIcon: Icons.task_alt_rounded,
                size: AppButtonSize.small,
                expand: false,
                isLoading: busy == 'sent',
                onPressed: isBusy ? null : _markSent,
              ),
            ]
          : r.status != 'pending'
              ? const []
              : [
                  AppButton(
                    label: s.reject,
                    variant: AppButtonVariant.outline,
                    color: p.error,
                    size: AppButtonSize.small,
                    expand: false,
                    isLoading: busy == 'reject',
                    onPressed: isBusy ? null : () => _decide(false),
                  ),
                  AppButton(
                    label: s.approve,
                    leadingIcon: Icons.check_rounded,
                    size: AppButtonSize.small,
                    expand: false,
                    isLoading: busy == 'approve',
                    onPressed: isBusy ? null : () => _decide(true),
                  ),
                ],
    );
  }
}
