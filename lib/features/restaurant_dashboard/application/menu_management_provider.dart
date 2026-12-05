import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/supabase/supabase_menu_item_repository.dart';
import '../domain/models/owner_menu_item.dart';
import '../domain/repositories/menu_item_repository.dart';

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
  const MenuItemActions(this._repository);

  final MenuItemRepository _repository;

  Future<void> create(String restaurantId, MenuItemInput input) =>
      _repository.create(restaurantId, input);

  /// Leaves `is_available` alone: editing a hidden dish must not re-list it.
  Future<void> update(String itemId, MenuItemInput input) =>
      _repository.update(itemId, input);

  Future<void> setAvailable(String itemId, bool isAvailable) =>
      _repository.setAvailable(itemId, isAvailable);

  Future<void> delete(String itemId) => _repository.delete(itemId);
}

final menuItemActionsProvider = Provider<MenuItemActions>(
  (ref) => MenuItemActions(ref.watch(menuItemRepositoryProvider)),
);
