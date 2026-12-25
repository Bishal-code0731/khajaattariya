import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/rating_badge.dart';
import '../../domain/models/restaurant_model.dart';
import 'home_heading.dart';
import 'slide_row.dart';

/// "Popular near you": big restaurant cards. The front card is the largest.
class PopularPanel extends StatefulWidget {
  const PopularPanel(
      {super.key,
      required this.restaurants,
      required this.side,
      required this.wide,
      required this.onOpen});

  final List<RestaurantModel> restaurants;
  final double side;
  final bool wide;
  final ValueChanged<RestaurantModel> onOpen;

  @override
  State<PopularPanel> createState() => _PopularPanelState();
}

class _PopularPanelState extends State<PopularPanel> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// 0 for the card in front, 1 for its neighbours.
  double _away(int index) {
    if (widget.wide) return 0;
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) {
      return index == 0 ? 0 : 1;
    }
    final end = _scroll.position.maxScrollExtent;
    if (end <= 0) return 0;
    final front = _scroll.offset / end * (widget.restaurants.length - 1);
    return (index - front).abs().clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeHeading(
              title: context.s.customer.popularNearYou,
              side: widget.side,
              wide: widget.wide),
          SlideRow(
            controller: _scroll,
            cardWidth: 236,
            side: widget.side,
            children: [
              for (final (i, r) in widget.restaurants.indexed)
                AnimatedBuilder(
                  animation: _scroll,
                  builder: (_, __) => _PopularCard(
                      restaurant: r,
                      away: _away(i),
                      onTap: () => widget.onOpen(r)),
                ),
            ],
          ),
        ],
      );
}

class _PopularCard extends StatelessWidget {
  const _PopularCard(
      {required this.restaurant, required this.away, required this.onTap});

  final RestaurantModel restaurant;
  final double away;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final s = context.s.customer;
    final text = context.text;
    final radius = BorderRadius.circular(20);
    final minutes = s.deliveryMinutes(r.deliveryTimeMin);
    return Semantics(
      button: true,
      label: [
        r.name,
        s.ratingSemantics(r.rating.toStringAsFixed(1), r.reviewCount),
        minutes,
        if (r.hasOffer) r.offer!.trim(),
      ].join('. '),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Transform.scale(
              scale: 1 - .09 * away,
              child: r.imageUrl.trim().isNotEmpty
                  ? AppNetworkImage(
                      url: r.imageUrl,
                      dish: DishKind.forRestaurant(
                          name: r.name, cuisine: r.cuisineType),
                      width: 236,
                      height: 158,
                      borderRadius: radius)
                  : Container(
                      height: 158,
                      decoration: BoxDecoration(
                          color: context.palette.surfaceAlt,
                          borderRadius: radius),
                      alignment: Alignment.center,
                      child: Transform.rotate(
                        angle: -.16 * away,
                        child: DishArt(
                            DishKind.forRestaurant(
                                name: r.name, cuisine: r.cuisineType),
                            size: 124),
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(r.name, style: text.h3),
            Text.rich(
              TextSpan(children: [
                ratingSpan(context, rating: r.rating),
                TextSpan(text: ' · $minutes'),
                if (r.hasOffer) ...[
                  const TextSpan(text: ' · '),
                  TextSpan(text: r.offer!.trim(), style: text.offer),
                ],
              ]),
              style: text.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
