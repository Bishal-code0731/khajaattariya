import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../application/order_operations_providers.dart';
import '../../domain/models/order_model.dart';
import 'cancel_reason_sheet.dart';

class AdminOrderTools extends ConsumerStatefulWidget {
  const AdminOrderTools({super.key, required this.order});
  final OrderModel order;

  @override
  ConsumerState<AdminOrderTools> createState() => _AdminOrderToolsState();
}

class _AdminOrderToolsState extends ConsumerState<AdminOrderTools> {
  String? _busy;

  Future<void> _run(
      String key, Future<void> Function() action, String success) async {
    setState(() => _busy = key);
    try {
      await action();
      if (mounted) AppSnackbar.success(context, success);
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _cancel() async {
    final reason =
        await CancelReasonSheet.show(context, actor: CancelActor.admin);
    if (reason == null || !mounted) return;
    final repo = ref.read(orderOperationsRepositoryProvider);
    await _run('cancel', () => repo.adminCancel(widget.order.id, reason),
        context.s.ops.orderCancelled);
  }

  Future<void> _release() async {
    final s = context.s.ops;
    final ok = await AppDialog.confirm(
      context,
      title: s.releaseRiderTitle,
      message: s.releaseRiderBody,
      confirmLabel: s.releaseRider,
      icon: Icons.swap_horiz_rounded,
    );
    if (!ok || !mounted) return;
    final repo = ref.read(orderOperationsRepositoryProvider);
    await _run('release', () => repo.adminReleaseRider(widget.order.id),
        s.riderReleased);
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    if (!order.status.isActive) return const SizedBox.shrink();
    final s = context.s.ops;
    final p = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.adminToolsTitle, style: context.text.overline),
          const SizedBox(height: AppSpacing.md),
          if (order.status == OrderStatus.assigned ||
              order.status == OrderStatus.pickedUp) ...[
            AppButton(
              label: s.releaseRider,
              leadingIcon: Icons.swap_horiz_rounded,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              isLoading: _busy == 'release',
              onPressed: _busy != null ? null : _release,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppButton(
            label: s.cancelOrderAction,
            leadingIcon: Icons.cancel_outlined,
            variant: AppButtonVariant.outline,
            color: p.error,
            size: AppButtonSize.medium,
            isLoading: _busy == 'cancel',
            onPressed: _busy != null ? null : _cancel,
          ),
        ],
      ),
    );
  }
}
