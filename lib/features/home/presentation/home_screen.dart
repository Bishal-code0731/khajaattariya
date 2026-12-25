import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/router/navigation_extensions.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../auth/application/auth_provider.dart';
import '../../orders/application/order_provider.dart';
import '../application/home_panels.dart';
import '../application/offers_provider.dart';
import '../application/restaurant_filter.dart';
import '../application/restaurant_provider.dart';
import '../domain/models/category_model.dart';
import '../domain/models/day_part.dart';
import '../domain/models/food_item_model.dart';
import 'widgets/category_rail.dart';
import 'widgets/customer_scaffold.dart';
import 'widgets/dish_panels.dart';
import 'widgets/dish_row.dart';
import 'widgets/home_header.dart';
import 'widgets/home_heading.dart';
import 'widgets/home_offers.dart';
import 'widgets/last_order_strip.dart';
import 'widgets/offer_popup.dart';
import 'widgets/popular_panel.dart';
import 'widgets/restaurant_card.dart';
import 'widgets/restaurant_filter_sheet.dart';
import '../../../shared/widgets/sliver_row_grid.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _dishesShown = 3;

  final _scrollController = ScrollController();
  CategoryModel? _category;
  bool _allDishes = false;
  RestaurantFilter _filter = const RestaurantFilter();
  Timer? _offerTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_maybeLoadMore);
    _offerTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) showNewOffer(context, ref, onOpen: _openRestaurant);
    });
  }

  @override
  void dispose() {
    _offerTimer?.cancel();
    _scrollController.removeListener(_maybeLoadMore);
    _scrollController.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!mounted || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(restaurantsProvider.notifier).loadMore();
    }
  }

  Future<void> _refresh() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user != null) ref.invalidate(recentOrdersProvider(user.id));
    ref
      ..invalidate(availableCouponsProvider)
      ..invalidate(bannersProvider)
      ..invalidate(dayPartDishesProvider)
      ..invalidate(dishesUpToProvider);
    if (_category != null) {
      ref.invalidate(foodsByCategoryProvider(_category!.id));
    }
    try {
      await Future.wait([
        ref.read(restaurantsProvider.notifier).refresh(),
        ref.read(categoriesProvider.notifier).refresh(),
      ]);
    } catch (_) {}
  }

  void _openRestaurant(String id) =>
      context.pushOnce('${RouteNames.restaurant}/$id');

  void _pickCategory(CategoryModel? category) => setState(() {
        _category = category;
        _allDishes = false;
      });

  void _clearAllFilters() => setState(() {
        _filter = const RestaurantFilter();
        _category = null;
      });

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final wide = Responsive.isDesktop(context);

    return CustomerScaffold(
      tab: CustomerTab.home,
      showCartBar: true,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.widePageWidth),
          child: LayoutBuilder(
            builder: (context, constraints) => RefreshIndicator(
              onRefresh: _refresh,
              color: context.palette.brand,
              edgeOffset: wide ? 0 : 120,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (!wide) HomeHeader(user: user),
                  ..._topSlivers(user?.id, constraints.maxWidth, wide),
                  if (_category != null)
                    ..._dishSlivers(_category!, constraints.maxWidth)
                  else
                    ..._panelSlivers(constraints.maxWidth, wide),
                  ..._restaurantSlivers(constraints.maxWidth, wide),
                  const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.xl)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The last or running order and the food categories.
  List<Widget> _topSlivers(String? userId, double width, bool wide) {
    final async = ref.watch(categoriesProvider);
    final categories = async.valueOrNull ?? const <CategoryModel>[];
    final Widget rail = async.isLoading && categories.isEmpty
        ? CategoryRailSkeleton(wide: wide)
        : categories.isEmpty
            ? const SizedBox.shrink()
            : CategoryRail(
                categories: categories,
                selectedId: _category?.id,
                onSelected: _pickCategory,
                wide: wide,
              );

    if (!wide) {
      return [
        if (userId != null)
          SliverToBoxAdapter(child: LastOrderStrip(userId: userId)),
        const SliverToBoxAdapter(
            child: HomeOffers(side: AppSpacing.screenHorizontal)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 18),
            child: rail,
          ),
        ),
      ];
    }
    final margin = CustomerScaffold.margin(width);
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(margin, AppSpacing.xl, margin, 0),
          child: Row(
            children: [
              Expanded(child: rail),
              if (userId != null) ...[
                const SizedBox(width: AppSpacing.xl),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: LastOrderStrip(userId: userId, wide: true),
                ),
              ],
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(child: HomeOffers(side: margin)),
    ];
  }

  /// Popular restaurants, food for this time of the day and the money filter.
  List<Widget> _panelSlivers(double width, bool wide) {
    final all = ref.watch(restaurantsProvider).valueOrNull;
    if (all == null || all.isEmpty) return const [];
    final side =
        wide ? CustomerScaffold.margin(width) : AppSpacing.screenHorizontal;
    final popular = popularRestaurants(all);
    return [
      if (popular.length > 1)
        SliverToBoxAdapter(
          child: PopularPanel(
              restaurants: popular,
              side: side,
              wide: wide,
              onOpen: (r) => _openRestaurant(r.id)),
        ),
      SliverToBoxAdapter(
        child: DayPartPanel(
            part: DayPart.at(ref.read(homeClockProvider)()),
            side: side,
            wide: wide),
      ),
      SliverToBoxAdapter(child: MoneyPanel(side: side, wide: wide)),
    ];
  }

  Widget _heading(String title, double width, bool wide, {Widget? action}) =>
      SliverToBoxAdapter(
        child: HomeHeading(
            title: title,
            side: wide
                ? CustomerScaffold.margin(width)
                : AppSpacing.screenHorizontal,
            wide: wide,
            action: action),
      );

  List<Widget> _dishSlivers(CategoryModel category, double width) {
    final s = context.s.customer;
    final wide = Responsive.isDesktop(context);
    final side = wide
        ? CustomerScaffold.margin(width) - AppSpacing.screenHorizontal
        : 0.0;
    final async = ref.watch(foodsByCategoryProvider(category.id));
    final items = async.valueOrNull;
    final heading = _heading(s.categoryDishesTitle(category.name), width, wide);

    if (items == null || items.isEmpty) {
      return [
        heading,
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: side),
          sliver: SliverToBoxAdapter(
            child: async.isLoading && items == null
                ? const RestaurantSkeleton()
                : async.hasError && items == null
                    ? AppErrorState(
                        error: async.error,
                        onRetry: () => ref
                            .invalidate(foodsByCategoryProvider(category.id)))
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenHorizontal),
                        child: Text(s.noDishesInCategory(category.name),
                            style: context.text.secondary),
                      ),
          ),
        ),
      ];
    }

    final columns = _columns(width);
    final limit = _dishesShown * columns;
    final shown = _allDishes ? items : items.take(limit).toList();
    return [
      heading,
      _grid(
        columns: columns,
        side: side,
        gap: 0,
        children: [
          for (final FoodItemModel item in shown)
            DishRow(key: ValueKey(item.id), item: item),
        ],
      ),
      if (items.length > shown.length)
        SliverToBoxAdapter(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: side + AppSpacing.sm),
              child: TextButton(
                onPressed: () => setState(() => _allDishes = true),
                child: Text(s.showAllDishes(items.length)),
              ),
            ),
          ),
        ),
    ];
  }

  int _columns(double width) => width >= 1200
      ? 4
      : width >= Responsive.desktopBreakpoint
          ? 3
          : width >= Responsive.tabletBreakpoint
              ? 2
              : 1;

  List<Widget> _restaurantSlivers(double width, bool wide) {
    final s = context.s.customer;
    final async = ref.watch(restaurantsProvider);
    final notifier = ref.read(restaurantsProvider.notifier);
    final all = async.valueOrNull;
    final category = _category;

    Set<String>? onlyIds;
    var categoryPending = false;
    if (category != null) {
      final dishes = ref.watch(foodsByCategoryProvider(category.id));
      onlyIds = dishes.valueOrNull?.map((d) => d.restaurantId).toSet();
      categoryPending = onlyIds == null && dishes.isLoading;
    }
    final visible = all == null ? null : _filter.apply(all, onlyIds: onlyIds);

    final columns = _columns(width);
    Widget grid(List<Widget> children) => _grid(
          columns: columns,
          side: wide ? CustomerScaffold.margin(width) : 0,
          gap: wide ? AppSpacing.xl : 0,
          children: children,
        );
    List<Widget> skeletons(int count) =>
        List.generate(count, (_) => RestaurantSkeleton(tile: wide));

    final slivers = <Widget>[
      _heading(
        // Without the dishes the list below is every restaurant.
        category == null || (onlyIds == null && !categoryPending)
            ? s.restaurantsTitle
            : s.restaurantsServing(category.name),
        width,
        wide,
        action: RestaurantSortButton(
            filter: _filter, onChanged: (f) => setState(() => _filter = f)),
      ),
    ];

    if ((async.isLoading && all == null) || categoryPending) {
      return slivers..add(grid(skeletons(columns * 2)));
    }
    if (all == null) {
      return slivers
        ..add(SliverToBoxAdapter(
          child: AppErrorState(
              error: async.error, onRetry: () => notifier.refresh()),
        ));
    }
    if (all.isEmpty) {
      return slivers
        ..add(SliverToBoxAdapter(
          child: AppEmptyState(
            icon: Icons.storefront_outlined,
            title: s.noRestaurantsTitle,
            subtitle: s.noRestaurantsBody,
          ),
        ));
    }
    if (visible!.isEmpty) {
      slivers.add(SliverToBoxAdapter(
        child: AppEmptyState(
          icon: Icons.filter_alt_off_outlined,
          title: s.noMatchesTitle,
          subtitle: s.noMatchesBody,
          action: AppButton(
            label: s.clearFilters,
            variant: AppButtonVariant.outline,
            expand: false,
            onPressed: _clearAllFilters,
          ),
        ),
      ));
      if (notifier.hasMore) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
      }
      return slivers;
    }

    slivers.add(grid([
      for (final r in visible)
        wide
            ? RestaurantTile(
                key: ValueKey(r.id),
                restaurant: r,
                onTap: () => _openRestaurant(r.id))
            : RestaurantRow(
                key: ValueKey(r.id),
                restaurant: r,
                onTap: () => _openRestaurant(r.id)),
    ]));

    if (notifier.hasMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
      slivers.add(grid(skeletons(columns)));
    } else {
      slivers.add(SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: Text(s.endOfList,
              textAlign: TextAlign.center, style: context.text.hint),
        ),
      ));
    }
    return slivers;
  }

  Widget _grid({
    required int columns,
    required double side,
    required double gap,
    required List<Widget> children,
  }) =>
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: side),
        sliver: SliverRowGrid(columns: columns, gap: gap, children: children),
      );
}
