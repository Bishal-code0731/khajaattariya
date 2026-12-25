import 'package:flutter/material.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/shimmer_loader.dart';
import '../../domain/models/category_model.dart';
import '../../../../shared/widgets/fitted_text.dart';

/// Grows with the text size, so names stay on one line.
double _itemWidth(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(68).clamp(68, 110);

/// Row of drawn food categories ("Momo", "Thali", …).
class CategoryRail extends StatelessWidget {
  const CategoryRail({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    this.wide = false,
  });

  final List<CategoryModel> categories;
  final String? selectedId;
  final ValueChanged<CategoryModel?> onSelected;

  /// Laptop: bigger pictures with more room between them.
  final bool wide;

  @override
  Widget build(BuildContext context) => _CategoryRow(
        wide: wide,
        children: [
          for (final c in categories)
            _CategoryButton(
              category: c,
              size: wide ? 64 : 56,
              selected: c.id == selectedId,
              onTap: () => onSelected(c.id == selectedId ? null : c),
            ),
        ],
      );
}

/// Spreads the items over the page when they fit, otherwise lets them scroll.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.children, this.wide = false});

  final List<Widget> children;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final margin = wide ? 0.0 : AppSpacing.screenHorizontal;
      final gap = wide ? 28.0 : AppSpacing.sm;
      final needed =
          children.length * _itemWidth(context) + (children.length - 1) * gap;
      final padding = EdgeInsets.symmetric(horizontal: margin);
      if (!wide && needed <= box.maxWidth - margin * 2) {
        return Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: children.length > 3
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.start,
            children: children,
          ),
        );
      }
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: children,
        ),
      );
    });
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({
    required this.category,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final CategoryModel category;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: category.name,
      excludeSemantics: true,
      child: Material(
        color: selected ? p.brandSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: _itemWidth(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                children: [
                  DishArt(
                      DishKind.firstOf(
                          [category.name, category.iconName ?? '']),
                      size: size),
                  const SizedBox(height: AppSpacing.xs),
                  FittedText(
                    category.name,
                    maxLines: null,
                    textAlign: TextAlign.center,
                    style: context.text.label
                        .copyWith(color: selected ? p.onBrandSoft : null),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Skeleton for [CategoryRail] while categories load.
class CategoryRailSkeleton extends StatelessWidget {
  const CategoryRailSkeleton({super.key, this.wide = false});

  final bool wide;

  @override
  Widget build(BuildContext context) => _CategoryRow(
        wide: wide,
        children: [
          for (var i = 0; i < 5; i++)
            SizedBox(
              width: _itemWidth(context),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xs),
                  AppShimmer(
                      width: 56,
                      height: 56,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg)),
                  const SizedBox(height: AppSpacing.sm),
                  const AppShimmer(width: 48, height: 12),
                ],
              ),
            ),
        ],
      );
}
