import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/quantity_stepper.dart';
import '../../../home/domain/models/food_item_model.dart';
import 'veg_mark.dart';

/// One dish on the menu. The picture stays on the right with + on its corner.
class MenuItemTile extends StatelessWidget {
  const MenuItemTile({
    super.key,
    required this.item,
    required this.quantity,
    required this.canOrder,
    required this.onAdd,
    required this.onRemove,
  });

  final FoodItemModel item;
  final int quantity;

  final bool canOrder;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  static const double _picture = 92;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final available = item.isAvailable;
    final description = item.description?.trim() ?? '';
    final offer = item.offer?.trim() ?? '';
    final canAdd = available && canOrder;

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Opacity(
              opacity: available ? 1 : 0.6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DishName(name: item.name, isVeg: item.isVeg),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: AppFormat.money(context, item.price)),
                      if (offer.isNotEmpty)
                        TextSpan(text: '  $offer', style: text.offer),
                    ]),
                    style: text.bodyLarge,
                  ),
                  if (description.isNotEmpty)
                    Text(description, style: text.secondary),
                  if (!available)
                    Text(context.s.customer.soldOut, style: text.label),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          SizedBox(
            width: _picture + 4,
            height: _picture + 8,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                InkWell(
                  onTap: canAdd ? onAdd : null,
                  excludeFromSemantics: true,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  child: Opacity(
                    opacity: available ? 1 : 0.5,
                    child: DishPicture(
                        url: item.imageUrl,
                        dish: DishKind.of(item.name),
                        size: _picture),
                  ),
                ),
                if (canAdd || quantity > 0)
                  Positioned(
                    right: quantity > 0 ? 0 : -4,
                    bottom: -2,
                    child: QuantityStepper(
                        quantity: quantity,
                        itemName: item.name,
                        onIncrement: onAdd,
                        onDecrement: onRemove),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
