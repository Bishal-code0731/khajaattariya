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
import '../../../cart/application/cart_notifier.dart';
import '../../../cart/presentation/widgets/item_options_sheet.dart';
import '../../../restaurant/presentation/widgets/veg_mark.dart';
import '../../domain/models/food_item_model.dart';

/// A dish outside its menu: tap opens the restaurant, + puts it in the cart.
class DishRow extends ConsumerWidget {
  const DishRow({super.key, required this.item, this.onUsed});

  final FoodItemModel item;

  /// Called when the row is opened or its dish added.
  final VoidCallback? onUsed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.customer;
    final text = context.text;
    final quantity = ref.watch(cartNotifierProvider
        .select((c) => c.quantityOf(item.restaurantId, item.id)));

    return InkWell(
      onTap: () {
        onUsed?.call();
        context.pushOnce('${RouteNames.restaurant}/${item.restaurantId}');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal, vertical: 9),
        child: Row(
          children: [
            DishPicture(url: item.imageUrl, dish: DishKind.of(item.name)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DishName(name: item.name, isVeg: item.isVeg),
                  Text(
                      '${item.restaurantName} · ${AppFormat.money(context, item.price)}',
                      style: text.secondary),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (item.restaurantOpen || quantity > 0)
              QuantityStepper(
                quantity: quantity,
                itemName: item.name,
                onIncrement: () {
                  onUsed?.call();
                  addFoodToCart(context, ref, item);
                },
                onDecrement: () => ref
                    .read(cartNotifierProvider.notifier)
                    .decrementQuantity(item.restaurantId, item.id),
              )
            else
              Text(s.closedNow, style: text.labelSecondary),
          ],
        ),
      ),
    );
  }
}
