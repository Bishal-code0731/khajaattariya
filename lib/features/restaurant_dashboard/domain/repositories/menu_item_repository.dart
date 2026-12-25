import '../models/owner_menu_item.dart';

class MenuItemInUseException implements Exception {
  const MenuItemInUseException();
}

abstract class MenuItemRepository {
  Future<List<OwnerMenuItem>> fetchOwnerItems(String restaurantId);

  Future<List<MenuCategory>> fetchCategories();

  Future<void> create(String restaurantId, MenuItemInput input);

  Future<void> update(String itemId, MenuItemInput input);

  Future<void> setAvailable(String itemId, bool isAvailable);

  Future<void> delete(String itemId);
}
