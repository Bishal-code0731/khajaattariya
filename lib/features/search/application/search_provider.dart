import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/application/auth_provider.dart';
import '../../home/domain/models/food_item_model.dart';
import '../../home/domain/models/restaurant_model.dart';
import '../data/supabase/supabase_search_repository.dart';
import '../domain/repositories/search_repository.dart';

part 'search_provider.g.dart';

final searchRepositoryProvider =
    Provider<SearchRepository>((ref) => SupabaseSearchRepository());

class SearchResults {
  final List<RestaurantModel> restaurants;
  final List<FoodItemModel> foodItems;

  const SearchResults({
    this.restaurants = const [],
    this.foodItems = const [],
  });

  bool get isEmpty => restaurants.isEmpty && foodItems.isEmpty;
}

@Riverpod(keepAlive: true)
class Search extends _$Search {
  @override
  AsyncValue<SearchResults> build() => const AsyncValue.data(SearchResults());

  String _lastQuery = '';
  int _requestId = 0;

  Future<void> search(String query) async {
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      _requestId++;
      _lastQuery = '';
      state = const AsyncValue.data(SearchResults());
      return;
    }

    if (trimmed == _lastQuery) return;
    _lastQuery = trimmed;
    final requestId = ++_requestId;

    state = const AsyncValue.loading();
    try {
      final repository = ref.read(searchRepositoryProvider);
      final results = await Future.wait([
        repository.searchRestaurants(trimmed),
        repository.searchFoodItems(trimmed),
      ]);

      if (requestId != _requestId) return;

      state = AsyncValue.data(
        SearchResults(
          restaurants: results[0] as List<RestaurantModel>,
          foodItems: results[1] as List<FoodItemModel>,
        ),
      );
    } catch (e) {
      if (requestId != _requestId) return;
      _lastQuery = '';
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  void clear() {
    _requestId++;
    _lastQuery = '';
    state = const AsyncValue.data(SearchResults());
  }
}

/// Newest first, without repeats, at most [recentSearchLimit].
List<String> withRecentSearch(List<String> saved, String query) {
  final q = query.trim();
  if (q.length < 2) return saved;
  return [
    q,
    ...saved.where((e) => e.toLowerCase() != q.toLowerCase()),
  ].take(recentSearchLimit).toList();
}

const recentSearchLimit = 5;

/// What this person searched for, kept on this device only.
@Riverpod(keepAlive: true)
class RecentSearches extends _$RecentSearches {
  late String _key;

  @override
  List<String> build() {
    final userId =
        ref.watch(authStateProvider.select((user) => user.valueOrNull?.id));
    _key = 'recent_searches_${userId ?? 'guest'}';
    _restore(_key);
    return const [];
  }

  Future<void> _restore(String key) async {
    final saved =
        (await SharedPreferences.getInstance()).getStringList(key) ?? const [];
    if (key == _key && state.isEmpty) state = saved;
  }

  Future<void> add(String query) => _save(withRecentSearch(state, query));

  Future<void> clear() => _save(const []);

  Future<void> _save(List<String> items) async {
    state = items;
    await (await SharedPreferences.getInstance()).setStringList(_key, items);
  }
}
