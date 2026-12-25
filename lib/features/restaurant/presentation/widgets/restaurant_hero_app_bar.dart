import 'package:flutter/material.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../home/domain/models/restaurant_model.dart';
import '../../../home/presentation/widgets/favourite_button.dart';
import '../../../../shared/widgets/fitted_text.dart';

/// Picture that folds into a bar with the restaurant's name.
class RestaurantHeroAppBar extends StatelessWidget {
  const RestaurantHeroAppBar({
    super.key,
    required this.restaurant,
    required this.collapsed,
    required this.expandedHeight,
    this.userId,
    this.isFavourite = false,
  });

  final RestaurantModel restaurant;
  final bool collapsed;
  final double expandedHeight;
  final String? userId;
  final bool isFavourite;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SliverAppBar(
      pinned: true,
      expandedHeight: expandedHeight,
      automaticallyImplyLeading: false,
      backgroundColor: p.background,
      surfaceTintColor: p.background,
      scrolledUnderElevation: 0,
      leadingWidth: 64,
      leading: Center(
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          style: IconButton.styleFrom(
              backgroundColor: collapsed ? p.background : p.surface),
          icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
          onPressed: () => context.safeBack(),
        ),
      ),
      titleSpacing: 0,
      title: ExcludeSemantics(
        excluding: !collapsed,
        child: AnimatedOpacity(
          opacity: collapsed ? 1 : 0,
          duration: AppMotion.fast,
          child: FittedText(restaurant.name,
              maxLines: 2, style: context.text.h2.copyWith(height: 1.25)),
        ),
      ),
      actions: [
        if (userId != null)
          Center(
            child: FavouriteButton(
              userId: userId!,
              restaurantId: restaurant.id,
              isFavourite: isFavourite,
            ),
          ),
        const SizedBox(width: AppSpacing.sm),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: AppNetworkImage(
          url: restaurant.imageUrl,
          dish: DishKind.forRestaurant(
              name: restaurant.name, cuisine: restaurant.cuisineType),
          height: expandedHeight,
          semanticLabel: restaurant.name,
        ),
      ),
    );
  }
}
