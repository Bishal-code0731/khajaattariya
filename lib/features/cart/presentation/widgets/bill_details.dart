import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';

/// Food, delivery and total. The server works out the final amount.
class BillDetails extends StatelessWidget {
  const BillDetails({
    super.key,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.orderCount,
  });

  final int subtotal;
  final int deliveryFee;
  final int discount;
  final int orderCount;

  int get total => subtotal + deliveryFee - discount;

  @override
  Widget build(BuildContext context) {
    final s = context.s.customer;
    final text = context.text;

    Widget line(String label, String value, {TextStyle? style}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
          child: Row(
            children: [
              Expanded(child: Text(label, style: style ?? text.bodyLarge)),
              Text(value, style: style ?? text.bodyLarge),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        line(s.food, AppFormat.money(context, subtotal)),
        line(orderCount > 1 ? s.deliveryOrders(orderCount) : s.delivery,
            AppFormat.money(context, deliveryFee)),
        if (discount > 0)
          line(s.discount, '− ${AppFormat.money(context, discount)}'),
        line(s.total, AppFormat.money(context, total), style: text.h2),
        Text(s.noOtherFees, style: text.secondary),
      ],
    );
  }
}
