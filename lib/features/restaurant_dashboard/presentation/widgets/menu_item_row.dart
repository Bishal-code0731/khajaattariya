import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../restaurant/presentation/widgets/veg_mark.dart';
import '../../domain/models/owner_menu_item.dart';

class MenuItemRow extends StatelessWidget {
  const MenuItemRow({
    super.key,
    required this.item,
    required this.isAvailable,
    required this.busy,
    required this.onToggle,
    required this.onEdit,
  });

  final OwnerMenuItem item;
  final bool isAvailable;
  final bool busy;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.restaurant;
    final text = context.text;
    final offer = item.offer?.trim() ?? '';
    return InkWell(
      onTap: busy ? null : onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal, vertical: 9),
        child: Row(
          children: [
            Opacity(
              opacity: isAvailable ? 1 : 0.45,
              child: DishPicture(
                  url: item.imageUrl, dish: DishKind.of(item.name), size: 60),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: item.name),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 7),
                          child: VegMark(isVeg: item.isVeg),
                        ),
                      ),
                    ]),
                    style: text.h3
                        .copyWith(color: isAvailable ? null : p.textSecondary),
                  ),
                  Text(
                    [
                      AppFormat.money(context, item.price),
                      if (!isAvailable)
                        s.hiddenFromCustomers
                      else if (offer.isNotEmpty)
                        offer,
                    ].join(' · '),
                    style: text.secondary,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            SizedBox(
              width: 60,
              height: 48,
              child: busy
                  ? const Center(child: AppLoader(size: 20))
                  : MergeSemantics(
                      child: Semantics(
                        label: s.availabilitySemantics(item.name, isAvailable),
                        child: Switch(value: isAvailable, onChanged: onToggle),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
