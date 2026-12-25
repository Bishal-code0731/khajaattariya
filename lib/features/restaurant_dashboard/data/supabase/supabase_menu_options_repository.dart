import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/backend/supabase/supabase_client.dart';
import '../../../home/domain/models/menu_option.dart';
import '../../domain/repositories/menu_options_repository.dart';

class SupabaseMenuOptionsRepository implements MenuOptionsRepository {
  SupabaseMenuOptionsRepository([SupabaseClient? client])
      : _client = client ?? supabase;

  final SupabaseClient _client;

  @override
  Future<List<MenuOptionGroup>> groupsFor(String menuItemId) async {
    final data = await _client
        .from('menu_option_groups')
        .select(
            'id, name, min_select, max_select, sort_order, menu_options(id, name, price_delta, is_available, sort_order)')
        .eq('menu_item_id', menuItemId)
        .order('sort_order');
    return [
      for (final g in data)
        MenuOptionGroup.fromMap(Map<String, dynamic>.from(g)),
    ];
  }

  @override
  Future<void> addGroup(String menuItemId,
      {required String name,
      required int minSelect,
      required int maxSelect}) async {
    final existing = await groupsFor(menuItemId);
    await _client.from('menu_option_groups').insert({
      'menu_item_id': menuItemId,
      'name': name.trim(),
      'min_select': minSelect,
      'max_select': maxSelect,
      'sort_order': existing.length,
    });
  }

  @override
  Future<void> deleteGroup(String groupId) =>
      _client.from('menu_option_groups').delete().eq('id', groupId);

  @override
  Future<void> addOption(String groupId,
      {required String name, required double priceDelta}) async {
    final count =
        await _client.from('menu_options').select('id').eq('group_id', groupId);
    await _client.from('menu_options').insert({
      'group_id': groupId,
      'name': name.trim(),
      'price_delta': priceDelta,
      'sort_order': count.length,
    });
  }

  @override
  Future<void> setOptionAvailable(String optionId, bool available) => _client
      .from('menu_options')
      .update({'is_available': available}).eq('id', optionId);

  @override
  Future<void> deleteOption(String optionId) =>
      _client.from('menu_options').delete().eq('id', optionId);
}
