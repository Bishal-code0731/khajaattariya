import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/quantity_stepper.dart';
import '../../application/cart_notifier.dart';
import '../../domain/models/cart_item_model.dart';
import '../../domain/models/cart_state.dart';

/// What is in the cart from one restaurant.
class CartGroup extends ConsumerWidget {
  const CartGroup({super.key, required this.group});

  final CartRestaurantGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cartNotifierProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
            header: true,
            child:
                Text(group.restaurantName, style: context.text.labelSecondary)),
        for (final item in group.items)
          _CartItemRow(
            key: ValueKey(item.lineKey),
            item: item,
            onAdd: () =>
                notifier.incrementQuantity(group.restaurantId, item.lineKey),
            onRemove: () =>
                notifier.decrementQuantity(group.restaurantId, item.lineKey),
          ),
        TextButton.icon(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, AppSpacing.minTouchTarget),
            textStyle: context.text.labelLarge,
          ),
          onPressed: () => context
              .pushOnce('${RouteNames.restaurant}/${group.restaurantId}'),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(context.s.customer.addMoreFood),
        ),
      ],
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow(
      {super.key,
      required this.item,
      required this.onAdd,
      required this.onRemove});

  final CartItem item;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          DishPicture(
              url: item.food.imageUrl, dish: DishKind.of(item.food.name)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.food.name, style: text.h3),
                if (item.options.isNotEmpty)
                  Text(item.optionsLabel, style: text.secondary),
                Text(AppFormat.money(context, item.totalPrice),
                    style: text.bodyLarge),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          QuantityStepper(
              quantity: item.quantity,
              itemName: item.food.name,
              onIncrement: onAdd,
              onDecrement: onRemove),
        ],
      ),
    );
  }
}
