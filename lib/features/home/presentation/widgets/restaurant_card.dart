import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/rating_badge.dart';
import '../../../../shared/widgets/shimmer_loader.dart';
import '../../../cart/application/delivery_fee_provider.dart';
import '../../domain/models/restaurant_model.dart';

/// "★ 4.8 · 25 min · Rs 30", or "★ 4.8 · Closed now".
TextSpan restaurantDetails(
    BuildContext context, WidgetRef ref, RestaurantModel r,
    {bool showCuisine = false}) {
  final s = context.s.customer;
  final fee = ref.watch(estimatedDeliveryFeeProvider);
  final feeText = fee == 0 ? s.freeDelivery : AppFormat.money(context, fee);
  return TextSpan(children: [
    ratingSpan(context,
        rating: r.reviewCount > 0 ? r.rating : 0, newLabel: s.newRestaurant),
    const TextSpan(text: ' · '),
    if (r.isOpen)
      TextSpan(
          text: '${s.deliveryMinutes(r.deliveryTimeMin)} · '
              '${showCuisine ? r.cuisineType : feeText}')
    else
      TextSpan(
          text: s.closedNow,
          style: TextStyle(
              color: context.palette.textPrimary, fontWeight: FontWeight.w600)),
  ]);
}

String _spoken(BuildContext context, RestaurantModel r) {
  final s = context.s.customer;
  return [
    r.name,
    r.cuisineType,
    if (r.reviewCount > 0)
      s.ratingSemantics(r.rating.toStringAsFixed(1), r.reviewCount)
    else
      s.newRestaurant,
    r.isOpen ? s.deliveryMinutes(r.deliveryTimeMin) : s.closedNow,
    if (r.hasOffer) r.offer!.trim(),
  ].join('. ');
}

/// Restaurant photo or drawing, grey while the restaurant is closed.
class _Picture extends StatelessWidget {
  const _Picture({required this.restaurant, this.width, required this.height});

  final RestaurantModel restaurant;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final picture = AppNetworkImage(
      url: r.imageUrl,
      dish: DishKind.forRestaurant(name: r.name, cuisine: r.cuisineType),
      width: width ?? double.infinity,
      height: height,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
    );
    return r.isOpen
        ? picture
        : ColorFiltered(
            colorFilter: const ColorFilter.matrix(_greyscale), child: picture);
  }
}

class _Offer extends StatelessWidget {
  const _Offer(this.restaurant);

  final RestaurantModel restaurant;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 110),
        child: Text(restaurant.offer!.trim(),
            textAlign: TextAlign.end, style: context.text.offer),
      );
}

/// One restaurant in a list.
class RestaurantRow extends ConsumerWidget {
  const RestaurantRow(
      {super.key, required this.restaurant, required this.onTap});

  final RestaurantModel restaurant;
  final VoidCallback onTap;

  static const double pictureSize = 82;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.text;
    final r = restaurant;
    return Semantics(
      button: true,
      label: _spoken(context, r),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal, vertical: 10),
          child: Row(
            children: [
              _Picture(restaurant: r, width: pictureSize, height: pictureSize),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(r.name, style: text.h3),
                        ),
                        if (r.hasOffer) ...[
                          const SizedBox(width: AppSpacing.sm),
                          _Offer(r),
                        ],
                      ],
                    ),
                    if (r.cuisineType.trim().isNotEmpty)
                      Text(r.cuisineType, style: text.secondary),
                    Text.rich(restaurantDetails(context, ref, r),
                        style: text.secondary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One restaurant in the laptop grid.
class RestaurantTile extends ConsumerWidget {
  const RestaurantTile(
      {super.key, required this.restaurant, required this.onTap});

  final RestaurantModel restaurant;
  final VoidCallback onTap;

  static const double pictureHeight = 150;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.text;
    final r = restaurant;
    return Semantics(
      button: true,
      label: _spoken(context, r),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        hoverColor: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Picture(restaurant: r, height: pictureHeight),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(r.name, style: text.h3),
                ),
                if (r.hasOffer) ...[
                  const SizedBox(width: AppSpacing.sm),
                  _Offer(r),
                ],
              ],
            ),
            Text.rich(restaurantDetails(context, ref, r, showCuisine: true),
                style: text.secondary),
          ],
        ),
      ),
    );
  }
}

const List<double> _greyscale = [
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0,
];

/// Placeholder for [RestaurantRow], or [RestaurantTile] when [tile] is set.
class RestaurantSkeleton extends StatelessWidget {
  const RestaurantSkeleton({super.key, this.tile = false});

  final bool tile;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radiusLg);
    const words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppShimmer(height: 16, width: 150),
        SizedBox(height: AppSpacing.sm),
        AppShimmer(height: 12, width: 110),
      ],
    );
    if (tile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppShimmer(
              height: RestaurantTile.pictureHeight, borderRadius: radius),
          const SizedBox(height: AppSpacing.md),
          words,
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal, vertical: 10),
      child: Row(
        children: [
          AppShimmer(
              width: RestaurantRow.pictureSize,
              height: RestaurantRow.pictureSize,
              borderRadius: radius),
          const SizedBox(width: AppSpacing.md),
          const Expanded(child: words),
        ],
      ),
    );
  }
}
