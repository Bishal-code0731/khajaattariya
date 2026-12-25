import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_logger.dart';
import '../data/supabase/supabase_menu_item_repository.dart';
import '../domain/models/owner_menu_item.dart';
import '../domain/repositories/menu_item_repository.dart';
import '../domain/repositories/restaurant_media_repository.dart';
import 'restaurant_media_upload.dart';

export '../domain/repositories/menu_item_repository.dart'
    show MenuItemInUseException;

final menuItemRepositoryProvider = Provider<MenuItemRepository>(
  (ref) => const SupabaseMenuItemRepository(),
);

/// Every dish of a restaurant, hidden ones included (owner view).
final ownerMenuItemsProvider = FutureProvider.autoDispose
    .family<List<OwnerMenuItem>, String>((ref, restaurantId) {
  return ref.watch(menuItemRepositoryProvider).fetchOwnerItems(restaurantId);
});

/// Active food categories (admin-managed) for the dish form's picker.
final menuCategoriesProvider =
    FutureProvider.autoDispose<List<MenuCategory>>((ref) {
  return ref.watch(menuItemRepositoryProvider).fetchCategories();
});

/// Owner writes to the restaurant's dishes.
class MenuItemActions {
  const MenuItemActions(this._repository, this._media);

  final MenuItemRepository _repository;
  final RestaurantMediaRepository _media;

  Future<void> create(String restaurantId, MenuItemInput input) =>
      _repository.create(restaurantId, input);

  /// Leaves `is_available` alone: editing a hidden dish must not re-list it.
  Future<void> update(String itemId, MenuItemInput input) =>
      _repository.update(itemId, input);

  Future<void> setAvailable(String itemId, bool isAvailable) =>
      _repository.setAvailable(itemId, isAvailable);

  Future<void> delete(String itemId, {String? imageUrl}) async {
    await _repository.delete(itemId);
    await discardPhotos([imageUrl]);
  }

  Future<void> discardPhotos(Iterable<String?> urls, {String? keep}) async {
    final kept = RestaurantMediaPaths.menuItemFromUrl(keep);
    final paths = {
      for (final url in urls) RestaurantMediaPaths.menuItemFromUrl(url),
    }.whereType<String>().where((p) => p != kept).toList();
    if (paths.isEmpty) return;
    try {
      await _media.remove(paths);
    } catch (e) {
      AppLogger.warning('menu', 'old dish photos not removed: $e');
    }
  }
}

final menuItemActionsProvider = Provider<MenuItemActions>(
  (ref) => MenuItemActions(ref.watch(menuItemRepositoryProvider),
      ref.watch(restaurantMediaRepositoryProvider)),
);
