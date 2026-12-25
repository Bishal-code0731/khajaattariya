import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../orders/application/order_provider.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../orders/presentation/order_again.dart';
import '../../../orders/presentation/widgets/order_labels.dart';
import '../../../orders/presentation/widgets/running_order_card.dart';

/// The order on its way, otherwise the last meal, ready to be ordered again.
/// Takes no room when there is neither.
class LastOrderStrip extends ConsumerWidget {
  const LastOrderStrip({super.key, required this.userId, this.wide = false});

  final String userId;

  /// Laptop: a bordered box beside the categories.
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders =
        ref.watch(recentOrdersProvider(userId)).valueOrNull ?? const [];
    final running = orders.where((o) => o.status.isActive).firstOrNull;
    final last = orders
        .where((o) => o.status == OrderStatus.delivered && o.items.isNotEmpty)
        .firstOrNull;
    if (running == null && last == null) return const SizedBox.shrink();

    if (wide) {
      return running != null
          ? RunningOrderCard(order: running)
          : _AgainBox(order: last!);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal, 14, AppSpacing.screenHorizontal, 0),
      child: running != null
          ? RunningOrderCard(order: running)
          : _AgainRow(order: last!),
    );
  }
}

class _AgainRow extends StatelessWidget {
  const _AgainRow({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
            header: true,
            child: Text(context.s.orders.orderAgain, style: text.h2)),
        const SizedBox(height: 10),
        Row(
          children: [
            DishPicture(
                url: order.restaurantImageUrl, dish: OrderLabels.dish(order)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(OrderLabels.itemsLine(context, order), style: text.h3),
                  Text(
                      '${OrderLabels.restaurant(context, order)} · '
                      '${AppFormat.money(context, order.totalAmount)}',
                      style: text.secondary),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            OrderAgainButton(order: order, label: context.s.customer.add),
          ],
        ),
      ],
    );
  }
}

class _AgainBox extends StatelessWidget {
  const _AgainBox({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DishPicture(
              url: order.restaurantImageUrl,
              dish: OrderLabels.dish(order),
              size: 56),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.s.orders.orderAgain, style: text.h3),
                Text(OrderLabels.itemsLine(context, order),
                    style: text.secondary),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          OrderAgainButton(order: order, label: context.s.customer.add),
        ],
      ),
    );
  }
}
