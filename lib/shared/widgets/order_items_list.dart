import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../features/orders/domain/models/order_item_model.dart';

class OrderItemsList extends StatelessWidget {
  const OrderItemsList(
      {super.key, required this.items, this.showSubtotals = false});

  final List<OrderItemModel> items;
  final bool showSubtotals;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(minWidth: 28),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: p.brandSoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                  ),
                  child: Text('${item.quantity}×',
                      textAlign: TextAlign.center,
                      style:
                          context.text.overline.copyWith(color: p.onBrandSoft)),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: context.text.body),
                      if (item.optionNames.isNotEmpty)
                        Text(item.optionsLabel, style: context.text.caption),
                    ],
                  ),
                ),
                if (showSubtotals)
                  Text(AppFormat.money(context, item.subtotal),
                      style:
                          context.text.price.copyWith(color: p.textSecondary)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Items in large text, to be read from an arm's length in the kitchen or at
/// the counter.
class LargeOrderItems extends StatelessWidget {
  const LargeOrderItems({super.key, required this.items});

  final List<OrderItemModel> items;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final size = text.h2.copyWith(fontWeight: FontWeight.w500);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 32),
                  child: Text('${item.quantity}',
                      style: text.h2.copyWith(color: context.palette.brand)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: size),
                      if (item.optionNames.isNotEmpty)
                        Text(item.optionsLabel,
                            style: text.bodyLarge.copyWith(
                                color: context.palette.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
