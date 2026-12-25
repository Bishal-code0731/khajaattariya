import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/scenes/thali_scene.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/models/order_model.dart';
import 'order_labels.dart';
import 'order_status_card.dart';

/// An order that is still on its way: what is happening now, in plain words.
class RunningOrderCard extends StatelessWidget {
  const RunningOrderCard({super.key, required this.order});

  final OrderModel order;

  String _status(BuildContext context) => order.status == OrderStatus.preparing
      ? context.s.orders.beingCooked
      : OrderStatusStyle.label(context, order.status);

  String _hint(BuildContext context) {
    final o = context.s.orders;
    if (order.paymentMethod != OrderPaymentMethod.cash &&
        order.paymentStatus == OrderPaymentStatus.pending) {
      return o.payPending;
    }
    return switch (order.status) {
      OrderStatus.pending => o.hintPending,
      OrderStatus.confirmed => o.hintConfirmed,
      OrderStatus.preparing => o.cookingTime,
      OrderStatus.ready => o.hintReady,
      OrderStatus.assigned => o.hintAssigned,
      _ => o.hintPickedUp,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    return Material(
      color: p.brandSoft,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushOnce('${RouteNames.orderDetail}/${order.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: 14),
          child: Row(
            children: [
              ThaliScene(level: thaliLevel(order.status), size: 72),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_status(context), style: text.h2),
                    Text(
                        '${OrderLabels.restaurant(context, order)} · '
                        '${AppFormat.money(context, order.totalAmount)}',
                        style: text.bodyLarge),
                    Text(_hint(context), style: text.secondary),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
