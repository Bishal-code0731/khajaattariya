import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/router/navigation_extensions.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../../shared/scenes/chiya_loader.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../../cart/presentation/widgets/view_cart_bar.dart';
import '../../home/application/restaurant_provider.dart';
import '../../home/presentation/widgets/dish_row.dart';
import '../../home/presentation/widgets/restaurant_card.dart';
import '../application/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  late final Search _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = ref.read(searchProvider.notifier);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _notifier.clear();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) ref.read(searchProvider.notifier).search(value);
    });
  }

  void _searchNow(String value) {
    _debounce?.cancel();
    _controller.value = TextEditingValue(
        text: value, selection: TextSelection.collapsed(offset: value.length));
    _remember();
    setState(() {});
    ref.read(searchProvider.notifier).search(value);
  }

  void _remember() =>
      ref.read(recentSearchesProvider.notifier).add(_controller.text);

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    ref.read(searchProvider.notifier).clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.customer;
    final state = ref.watch(searchProvider);
    final query = _controller.text.trim();

    Widget body;
    if (query.isEmpty) {
      body = _IdleView(onPick: _searchNow);
    } else {
      body = state.when(
        loading: () => ChiyaLoader(
          skeleton: const AppShimmerCardList(count: 6, itemHeight: 72),
          onRetry: () => ref.read(searchProvider.notifier).search(query),
        ),
        error: (e, _) => AppErrorState(
            error: e,
            onRetry: () => ref.read(searchProvider.notifier).search(query)),
        data: (results) => results.isEmpty
            ? AppEmptyState(
                icon: Icons.search_off_rounded,
                title: s.noResultsTitle(query),
                subtitle: s.noResultsBody,
              )
            : _ResultsList(results: results, onUsed: _remember),
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        toolbarHeight: 68,
        title: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: _bodyWidth),
            padding: const EdgeInsets.only(
                left: AppSpacing.xs, right: AppSpacing.screenHorizontal),
            child: Row(children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.safeBack(),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppSearchField(
                  hint: s.searchHint,
                  controller: _controller,
                  autofocus: true,
                  onChanged: _onChanged,
                  onSubmitted: _searchNow,
                  onClear: query.isEmpty ? null : _clear,
                ),
              ),
            ]),
          ),
        ),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _bodyWidth),
                  child: body),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const ViewCartBar(),
    );
  }
}

const _bodyWidth = 720.0;

class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal, AppSpacing.md, AppSpacing.sm, 0),
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                    header: true, child: Text(title, style: context.text.h2)),
              ),
              if (action != null) action!,
            ],
          ),
        ),
      );
}

/// Before typing: earlier searches (or some ideas) and dishes ready to add.
class _IdleView extends ConsumerWidget {
  const _IdleView({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.customer;
    final recent = ref.watch(recentSearchesProvider);
    final dishes = ref.watch(popularItemsProvider).valueOrNull ?? const [];

    Widget term(IconData icon, String label, String term) => InkWell(
          onTap: () => onPick(term),
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.sm),
            child: Row(
              children: [
                Icon(icon, color: context.palette.textSecondary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(label, style: context.text.bodyLarge),
                ),
              ],
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (recent.isNotEmpty) ...[
          _Heading(
            s.recentSearches,
            action: TextButton(
              onPressed: ref.read(recentSearchesProvider.notifier).clear,
              child: Text(s.clearRecent),
            ),
          ),
          for (final q in recent) term(Icons.schedule_rounded, q, q),
        ] else ...[
          _Heading(s.trySearching),
          for (final (label, word) in s.suggestions.take(3))
            term(Icons.search_rounded, label, word),
        ],
        if (dishes.isNotEmpty) ...[
          _Heading(s.dishesToTry),
          for (final item in dishes)
            DishRow(key: ValueKey(item.id), item: item),
        ],
      ],
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.results, required this.onUsed});

  final SearchResults results;
  final VoidCallback onUsed;

  @override
  Widget build(BuildContext context) {
    final s = context.s.customer;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (results.restaurants.isNotEmpty) ...[
          _Heading(s.resultsRestaurants),
          for (final r in results.restaurants)
            RestaurantRow(
              key: ValueKey(r.id),
              restaurant: r,
              onTap: () {
                onUsed();
                context.pushOnce('${RouteNames.restaurant}/${r.id}');
              },
            ),
        ],
        if (results.foodItems.isNotEmpty) ...[
          _Heading(s.resultsDishes),
          for (final f in results.foodItems)
            DishRow(key: ValueKey(f.id), item: f, onUsed: onUsed),
        ],
      ],
    );
  }
}
