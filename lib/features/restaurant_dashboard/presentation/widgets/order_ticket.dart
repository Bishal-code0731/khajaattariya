import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/scenes/bill_scene.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/order_items_list.dart';
import '../../../../shared/widgets/said_note.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../payments/application/payment_provider.dart';
import 'order_moves.dart';

String paymentLine(BuildContext context, OrderModel order) {
  final s = context.s.restaurant;
  if (!order.paymentReady) return context.s.ops.awaitingPayment;
  if (order.paymentStatus == OrderPaymentStatus.refunded) {
    return context.s.ops.refunded;
  }
  return switch (order.paymentMethod) {
    OrderPaymentMethod.cash => s.cashPay,
    OrderPaymentMethod.khalti => s.paidKhalti,
    OrderPaymentMethod.esewa => s.paidEsewa,
  };
}

/// A new order as a kitchen ticket, in text that can be read from the stove.
class OrderTicket extends ConsumerStatefulWidget {
  const OrderTicket({super.key, required this.order});

  final OrderModel order;

  @override
  ConsumerState<OrderTicket> createState() => _OrderTicketState();
}

class _OrderTicketState extends ConsumerState<OrderTicket> with OrderMoves {
  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final s = context.s.restaurant;
    final text = context.text;
    final p = context.palette;
    final note = order.notes?.trim() ?? '';
    final limit = int.tryParse(ref
                .watch(platformSettingsProvider)
                .valueOrNull?['order_accept_timeout_minutes'] ??
            '') ??
        15;
    final waited = DateTime.now()
        .difference((order.paymentReadyAt ?? order.createdAt).toLocal())
        .inMinutes;
    final left = limit - waited;

    return BillPaper(
      child: Semantics(
        container: true,
        child: InkWell(
          onTap: () => openOrderDetails(context, order),
          child: Padding(
            padding:
                const EdgeInsets.fromLTRB(18, AppSpacing.lg, 18, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Semantics(
                        hint: s.openOrderHint,
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(
                                text: AppFormat.orderCode(order.id),
                                style: text.label),
                            TextSpan(text: ' · ${paymentLine(context, order)}'),
                          ]),
                          style: text.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(AppFormat.money(context, order.totalAmount),
                        style: text.price),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                LargeOrderItems(items: order.items),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SaidNote(note),
                ],
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: s.accept,
                  isLoading: moving == OrderStatus.confirmed,
                  onPressed: moving != null
                      ? null
                      : () => moveOrder(order, OrderStatus.confirmed),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(left > 0 ? s.acceptWithin(left) : s.acceptNow,
                          style: text.label.copyWith(color: p.accentText)),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.only(left: AppSpacing.md),
                        minimumSize: const Size(48, 48),
                        foregroundColor: p.textSecondary,
                        textStyle: text.h3,
                      ),
                      onPressed:
                          moving != null ? null : () => cancelOrder(order),
                      child: Text(s.cantTakeIt),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
