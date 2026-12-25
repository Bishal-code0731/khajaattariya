import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/order_items_list.dart';
import '../../../../shared/widgets/said_note.dart';
import '../../../orders/domain/models/order_model.dart';
import 'order_moves.dart';
import 'order_ticket.dart';

/// An order after it was accepted: one line on a phone, a card on the board.
class KitchenOrder extends ConsumerStatefulWidget {
  const KitchenOrder({super.key, required this.order, this.card = false});

  final OrderModel order;
  final bool card;

  @override
  ConsumerState<KitchenOrder> createState() => _KitchenOrderState();
}

class _KitchenOrderState extends ConsumerState<KitchenOrder> with OrderMoves {
  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final step = nextKitchenStep(context, order);
    final state =
        '${AppFormat.orderCode(order.id)} · ${kitchenStateLine(context, ref, order)}';
    void open() => showKitchenOrder(context, order);
    Widget? button({required bool expand}) => step == null
        ? null
        : AppButton(
            label: step.label,
            variant: AppButtonVariant.tonal,
            size: expand ? AppButtonSize.large : AppButtonSize.medium,
            expand: expand,
            pill: !expand,
            isLoading: moving == step.to,
            onPressed: moving != null ? null : () => moveOrder(order, step.to),
          );
    return widget.card
        ? _card(context, state, button(expand: true), open)
        : _row(context, state, button(expand: false), open);
  }

  String get _note => widget.order.notes?.trim() ?? '';

  Widget _row(
      BuildContext context, String state, Widget? button, VoidCallback open) {
    final text = context.text;
    return InkWell(
      onTap: open,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal, vertical: AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(itemsLine(widget.order.items), style: text.h3),
                  if (_note.isNotEmpty && button != null)
                    Text('“$_note”',
                        style: text.body
                            .copyWith(color: context.palette.accentText)),
                  Text(state, style: text.secondary),
                ],
              ),
            ),
            if (button != null) ...[
              const SizedBox(width: AppSpacing.md),
              button,
            ],
          ],
        ),
      ),
    );
  }

  Widget _card(
      BuildContext context, String state, Widget? button, VoidCallback open) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(state, style: context.text.secondary),
          const SizedBox(height: AppSpacing.xs),
          LargeOrderItems(items: widget.order.items),
          if (_note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            SaidNote(_note),
          ],
          if (button != null) ...[
            const SizedBox(height: AppSpacing.md),
            button,
          ],
        ],
      ),
    );
  }
}

/// Everything about one order, with its next step.
Future<void> showKitchenOrder(BuildContext context, OrderModel order) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _KitchenOrderSheet(order: order),
    );

class _KitchenOrderSheet extends ConsumerStatefulWidget {
  const _KitchenOrderSheet({required this.order});

  final OrderModel order;

  @override
  ConsumerState<_KitchenOrderSheet> createState() => _KitchenOrderSheetState();
}

class _KitchenOrderSheetState extends ConsumerState<_KitchenOrderSheet>
    with OrderMoves {
  Future<void> _closeAfter(Future<bool> action) async {
    if (await action && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final s = context.s.restaurant;
    final text = context.text;
    final step = nextKitchenStep(context, order);
    final note = order.notes?.trim() ?? '';
    const gap = SizedBox(height: AppSpacing.md);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
            AppSpacing.screenHorizontal, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppFormat.orderCode(order.id), style: text.h2),
            Text(kitchenStateLine(context, ref, order), style: text.secondary),
            gap,
            LargeOrderItems(items: order.items),
            if (note.isNotEmpty) ...[gap, SaidNote(note)],
            gap,
            Row(
              children: [
                Expanded(
                    child: Text(paymentLine(context, order),
                        style: text.secondary)),
                Text(AppFormat.money(context, order.totalAmount),
                    style: text.price),
              ],
            ),
            gap,
            if (order.status == OrderStatus.pending && !order.paymentReady) ...[
              Text(context.s.ops.awaitingPaymentHint, style: text.secondary),
              gap,
            ],
            if (step != null) ...[
              AppButton(
                label: step.label,
                isLoading: moving == step.to,
                onPressed: moving != null
                    ? null
                    : () => _closeAfter(moveOrder(order, step.to)),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            AppButton(
              label: s.orderDetailsAndPhones,
              variant: AppButtonVariant.outline,
              onPressed: () {
                Navigator.of(context).pop();
                openOrderDetails(context, order);
              },
            ),
            if (order.status == OrderStatus.confirmed) ...[
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: context.s.ops.cancelConfirmedOrder,
                variant: AppButtonVariant.text,
                color: context.palette.error,
                isLoading: moving == OrderStatus.cancelled,
                onPressed: moving != null
                    ? null
                    : () => _closeAfter(cancelOrder(order)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
