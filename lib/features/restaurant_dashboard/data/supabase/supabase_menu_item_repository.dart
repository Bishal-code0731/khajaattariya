import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/owner_menu_item.dart';
import '../../domain/repositories/menu_item_repository.dart';

class SupabaseMenuItemRepository implements MenuItemRepository {
  const SupabaseMenuItemRepository();

  @override
  Future<List<OwnerMenuItem>> fetchOwnerItems(String restaurantId) async {
    final data = await supabase
        .from('menu_items')
        .select()
        .eq('restaurant_id', restaurantId)
        .order('sort_order', ascending: true)
        .order('name', ascending: true);
    return (data as List)
        .map((m) => OwnerMenuItem.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<MenuCategory>> fetchCategories() async {
    final data = await supabase
        .from('categories')
        .select('id, name')
        .eq('is_active', true)
        .order('sort_order', ascending: true);
    return (data as List)
        .map((m) => MenuCategory.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> create(String restaurantId, MenuItemInput input) async {
    await supabase.from('menu_items').insert({
      ...input.toMap(),
      'restaurant_id': restaurantId,
      'is_available': true,
    });
  }

  @override
  Future<void> update(String itemId, MenuItemInput input) async {
    final updated = await supabase
        .from('menu_items')
        .update(input.toMap())
        .eq('id', itemId)
        .select('id');
    if (updated.isEmpty) throw StateError('menu item not updated');
  }

  @override
  Future<void> setAvailable(String itemId, bool isAvailable) async {
    final updated = await supabase
        .from('menu_items')
        .update({'is_available': isAvailable})
        .eq('id', itemId)
        .select('id');
    if (updated.isEmpty) throw StateError('menu item not updated');
  }

  @override
  Future<void> delete(String itemId) async {
    try {
      final deleted = await supabase
          .from('menu_items')
          .delete()
          .eq('id', itemId)
          .select('id');
      if (deleted.isEmpty) throw StateError('menu item not deleted');
    } catch (e) {
      if (_isForeignKeyViolation(e)) throw const MenuItemInUseException();
      rethrow;
    }
  }

  static bool _isForeignKeyViolation(Object e) {
    final text = e.toString().toLowerCase();
    return text.contains('23503') || text.contains('foreign key');
  }
}
