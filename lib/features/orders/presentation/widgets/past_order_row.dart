import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../reviews/presentation/rate_order_sheet.dart';
import '../../application/order_provider.dart';
import '../../domain/models/order_model.dart';
import '../order_again.dart';
import 'order_labels.dart';

/// A finished order: what it was, when, and "Again".
class PastOrderRow extends StatelessWidget {
  const PastOrderRow(
      {super.key, required this.order, this.askForRating = false});

  final OrderModel order;

  /// Offers "Rate" while the order has no rating. Older orders can still be
  /// rated from their own page.
  final bool askForRating;

  @override
  Widget build(BuildContext context) {
    final o = context.s.orders;
    final text = context.text;
    final cancelled = order.status == OrderStatus.cancelled;
    final day = AppFormat.dayMonth(context, order.createdAt);

    return InkWell(
      onTap: () => context.pushOnce('${RouteNames.orderDetail}/${order.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal, vertical: 14),
        child: Row(
          children: [
            DishPicture(
                url: order.restaurantImageUrl, dish: OrderLabels.dish(order)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(OrderLabels.restaurant(context, order), style: text.h3),
                  Text(OrderLabels.itemsLine(context, order),
                      style: text.secondary),
                  Text(
                      '${cancelled ? o.cancelledOn(day) : day} · '
                      '${AppFormat.money(context, order.totalAmount)}',
                      style: text.secondary),
                  if (askForRating) _RateButton(order: order),
                ],
              ),
            ),
            if (!cancelled) ...[
              const SizedBox(width: AppSpacing.sm),
              OrderAgainButton(order: order, label: o.again, openCart: true),
            ],
          ],
        ),
      ),
    );
  }
}

class _RateButton extends ConsumerWidget {
  const _RateButton({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rated = ref.watch(orderRatingProvider(order.id)).valueOrNull;
    if (rated != false) return const SizedBox.shrink();
    return TextButton.icon(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        alignment: Alignment.centerLeft,
        minimumSize: const Size(AppSpacing.minTouchTarget, 44),
      ),
      icon: const Icon(Icons.star_outline_rounded, size: 20),
      label: Text(context.s.orders.rate),
      onPressed: () => RateOrderSheet.show(
        context,
        orderId: order.id,
        customerId: order.customerId,
        restaurantId: order.restaurantId,
        restaurantName: OrderLabels.restaurant(context, order),
      ),
    );
  }
}
