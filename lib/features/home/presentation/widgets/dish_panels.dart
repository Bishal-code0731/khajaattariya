import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/fitted_text.dart';
import '../../../../shared/widgets/quantity_stepper.dart';
import '../../../../shared/widgets/shimmer_loader.dart';
import '../../../cart/application/cart_notifier.dart';
import '../../../cart/presentation/widgets/item_options_sheet.dart';
import '../../../restaurant/presentation/widgets/veg_mark.dart';
import '../../application/home_panels.dart';
import '../../domain/models/day_part.dart';
import '../../domain/models/food_item_model.dart';
import 'home_heading.dart';
import 'slide_row.dart';

/// + that puts the dish in the cart, then − 1 + as in the menu.
class _QuickAdd extends ConsumerWidget {
  const _QuickAdd(this.item, {this.filled = false});

  final FoodItemModel item;
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) => QuantityStepper(
        itemName: item.name,
        filled: filled,
        quantity: ref.watch(cartNotifierProvider
            .select((c) => c.quantityOf(item.restaurantId, item.id))),
        onIncrement: () => addFoodToCart(context, ref, item),
        onDecrement: () => ref
            .read(cartNotifierProvider.notifier)
            .decrementQuantity(item.restaurantId, item.id),
      );
}

void _open(BuildContext context, FoodItemModel item) =>
    context.pushOnce('${RouteNames.restaurant}/${item.restaurantId}');

/// Dishes for this time of the day on round plates.
class DayPartPanel extends ConsumerWidget {
  const DayPartPanel(
      {super.key, required this.part, required this.side, required this.wide});

  final DayPart part;
  final double side;
  final bool wide;

  /// One dish alone looks like a mistake.
  static const _fewest = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dayPartDishesProvider(part));
    final dishes = mixRestaurants(async.valueOrNull ?? const []);
    final loading = async.isLoading && !async.hasValue;
    if (!loading && dishes.length < _fewest) return const SizedBox.shrink();

    final s = context.s.customer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeHeading(
          title: switch (part) {
            DayPart.morning => s.dayMorning,
            DayPart.lunch => s.dayLunch,
            DayPart.tea => s.dayTea,
            DayPart.dinner => s.dayDinner,
          },
          side: side,
          wide: wide,
        ),
        SlideRow(
          key: ValueKey(loading),
          cardWidth: _Plate.size,
          side: side,
          gap: AppSpacing.lg,
          children: loading
              ? [
                  for (var i = 0; i < 4; i++)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 52),
                      child: AppShimmer(
                          height: _Plate.size,
                          borderRadius: BorderRadius.all(
                              Radius.circular(_Plate.size / 2))),
                    ),
                ]
              : [for (final d in dishes) _Plate(d)],
        ),
      ],
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate(this.item);

  final FoodItemModel item;

  static const double size = 104;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final hasPhoto = item.imageUrl.trim().isNotEmpty;
    return InkWell(
      onTap: () => _open(context, item),
      borderRadius: const BorderRadius.vertical(
          top: Radius.circular(size / 2), bottom: Radius.circular(14)),
      child: Column(
        children: [
          SizedBox(
            height: size + 4,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: p.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.border),
                  ),
                  alignment: Alignment.center,
                  child: hasPhoto
                      ? AppNetworkImage(
                          url: item.imageUrl,
                          dish: DishKind.of(item.name),
                          width: size - 2,
                          height: size - 2,
                          borderRadius: BorderRadius.circular(size / 2))
                      : DishArt(DishKind.of(item.name), size: 74),
                ),
                // Wider than the plate, so two digits fit as well.
                PositionedDirectional(
                    start: -8,
                    end: 0,
                    bottom: 0,
                    child: Align(
                        alignment: AlignmentDirectional.bottomEnd,
                        child: _QuickAdd(item, filled: true))),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedText(item.name,
              maxLines: null,
              textAlign: TextAlign.center,
              style: text.label.copyWith(fontWeight: FontWeight.w600)),
          Text(AppFormat.money(context, item.price),
              textAlign: TextAlign.center, style: text.secondary),
        ],
      ),
    );
  }
}

/// Dishes for an amount of money the customer picks.
class MoneyPanel extends ConsumerStatefulWidget {
  const MoneyPanel({super.key, required this.side, required this.wide});

  final double side;
  final bool wide;

  @override
  ConsumerState<MoneyPanel> createState() => _MoneyPanelState();
}

class _MoneyPanelState extends ConsumerState<MoneyPanel> {
  int _amount = 150;

  @override
  Widget build(BuildContext context) {
    final s = context.s.customer;
    final async = ref.watch(dishesUpToProvider(_amount));
    final dishes = async.valueOrNull;
    final side = EdgeInsets.symmetric(horizontal: widget.side);

    final Widget body;
    if (dishes == null && async.hasError) {
      body = Padding(
        padding: side,
        child: Row(
          children: [
            Expanded(
                child: Text(s.dishesNotLoaded, style: context.text.secondary)),
            TextButton(
              onPressed: () => ref.invalidate(dishesUpToProvider(_amount)),
              child: Text(context.s.common.retry),
            ),
          ],
        ),
      );
    } else if (dishes != null && dishes.isEmpty) {
      body = Padding(
        padding: side.copyWith(top: AppSpacing.sm, bottom: AppSpacing.sm),
        child: Text(s.noDishesUpTo(AppFormat.money(context, _amount)),
            style: context.text.secondary),
      );
    } else {
      // Two rows, or one when there are only a few dishes.
      final rows = dishes != null && dishes.length < 4 ? 1 : 2;
      body = SlideRow(
        key: ValueKey((_amount, dishes == null)),
        // Room for the name next to − 1 +, and a glimpse of the next card.
        cardWidth: (MediaQuery.sizeOf(context).width - 70).clamp(276, 312),
        side: widget.side,
        children: [
          for (var i = 0; i < (dishes?.length ?? 4); i += rows)
            Column(
              spacing: 10,
              children: [
                for (var j = i; j < i + rows; j++)
                  if (dishes == null)
                    const AppShimmer(height: 64)
                  else if (j < dishes.length)
                    _MoneyRow(dishes[j]),
              ],
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeHeading(
            title: s.dishesUpTo(AppFormat.money(context, _amount)),
            side: widget.side,
            wide: widget.wide),
        Padding(
          padding: side.copyWith(bottom: AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final amount in dishAmounts)
                ChoiceChip(
                  label: Text(AppFormat.money(context, amount)),
                  selected: amount == _amount,
                  onSelected: (_) => setState(() => _amount = amount),
                ),
            ],
          ),
        ),
        body,
      ],
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow(this.item);

  final FoodItemModel item;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return InkWell(
      onTap: () => _open(context, item),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Row(
        children: [
          DishPicture(
              url: item.imageUrl, dish: DishKind.of(item.name), size: 64),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, box) => DishName(
                      name: item.name,
                      isVeg: item.isVeg,
                      style: FittedText.forWords(
                          context, item.name, text.h3, box.maxWidth)),
                ),
                Text(
                    '${AppFormat.money(context, item.price)} · ${item.restaurantName}',
                    style: text.secondary),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          _QuickAdd(item),
        ],
      ),
    );
  }
}
