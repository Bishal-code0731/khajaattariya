import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../payments/application/payment_provider.dart';
import '../../../rider/application/rider_delivery_providers.dart';

class DoorstepPanel extends ConsumerStatefulWidget {
  const DoorstepPanel({super.key, required this.order});

  final OrderModel order;

  @override
  ConsumerState<DoorstepPanel> createState() => _DoorstepPanelState();
}

class _DoorstepPanelState extends ConsumerState<DoorstepPanel> {
  Timer? _tick;
  String? _busy;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  int get _waitMinutes {
    final raw = ref.read(platformSettingsProvider).valueOrNull;
    return int.tryParse(raw?['unreachable_wait_minutes'] ?? '') ?? 10;
  }

  Future<void> _arrive() async {
    setState(() => _busy = 'arrive');
    try {
      await ref
          .read(riderDeliveryRepositoryProvider)
          .markArrived(widget.order.id);
      if (mounted) AppSnackbar.success(context, context.s.ops.arrivedSent);
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _reportFailed() async {
    final s = context.s.ops;
    final reason = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.palette.surface,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.failedTitle, style: ctx.text.h2),
              const SizedBox(height: AppSpacing.xs),
              Text(s.failedHint, style: ctx.text.secondary),
              const SizedBox(height: AppSpacing.md),
              for (final r in s.failedReasons)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.report_outlined),
                  title: Text(r, style: ctx.text.body),
                  onTap: () => Navigator.of(ctx).pop(r),
                ),
            ],
          ),
        ),
      ),
    );
    if (reason == null || !mounted) return;
    final sure = await AppDialog.confirm(
      context,
      title: s.reportFailed,
      message: s.failedConfirm(reason),
      confirmLabel: s.reportFailed,
      destructive: true,
      icon: Icons.report_outlined,
    );
    if (!sure || !mounted) return;
    setState(() => _busy = 'fail');
    try {
      await ref
          .read(riderDeliveryRepositoryProvider)
          .reportFailedDelivery(widget.order.id, reason);
      if (mounted) AppSnackbar.success(context, s.failedDone);
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final p = context.palette;
    final arrivedAt = widget.order.arrivedAt;

    if (arrivedAt == null) {
      return AppButton(
        label: s.iveArrived,
        leadingIcon: Icons.where_to_vote_outlined,
        variant: AppButtonVariant.outline,
        size: AppButtonSize.medium,
        isLoading: _busy == 'arrive',
        onPressed: _busy != null ? null : _arrive,
      );
    }

    final waited = DateTime.now().difference(arrivedAt.toLocal());
    final left = (_waitMinutes - waited.inSeconds / 60).ceil();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: p.warningSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.arrivedAtLine(AppFormat.time(context, arrivedAt)),
              style: context.text.label),
          if (left > 0) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(s.waitMore(left), style: context.text.caption),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: s.cantReach,
            leadingIcon: Icons.phone_disabled_outlined,
            variant: AppButtonVariant.outline,
            color: p.error,
            size: AppButtonSize.medium,
            isLoading: _busy == 'fail',
            onPressed: _busy != null || left > 0 ? null : _reportFailed,
          ),
        ],
      ),
    );
  }
}
