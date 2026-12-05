import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/backend/supabase/supabase_client.dart';
import '../domain/models/owner_restaurant.dart';

final ownerRestaurantProvider = FutureProvider.autoDispose
    .family<OwnerRestaurant?, String>((ref, ownerId) async {
  final rows = await supabase
      .from('restaurants')
      .select(OwnerRestaurant.columns)
      .eq('owner_id', ownerId)
      .order('created_at', ascending: false)
      .limit(1);
  return rows.isEmpty ? null : OwnerRestaurant.fromMap(rows.first);
});

class OwnerRestaurantActions {
  const OwnerRestaurantActions();

  Future<void> setOpen(String restaurantId, bool isOpen) async {
    final updated = await supabase
        .from('restaurants')
        .update({'is_open': isOpen})
        .eq('id', restaurantId)
        .select('id');
    if (updated.isEmpty) throw StateError('restaurant row not updated');
  }

  Future<void> setBusy(String restaurantId, int extraMinutes) async {
    final updated = await supabase
        .from('restaurants')
        .update({
          'busy_extra_minutes': extraMinutes,
          'busy_until': extraMinutes == 0
              ? null
              : DateTime.now()
                  .toUtc()
                  .add(const Duration(hours: 2))
                  .toIso8601String(),
        })
        .eq('id', restaurantId)
        .select('id');
    if (updated.isEmpty) throw StateError('restaurant row not updated');
  }

  Future<void> updateDetails(
      String restaurantId, RestaurantDetailsInput input) async {
    final updated = await supabase
        .from('restaurants')
        .update(input.toMap())
        .eq('id', restaurantId)
        .select('id');
    if (updated.isEmpty) throw StateError('restaurant row not updated');
  }
}

final ownerRestaurantActionsProvider = Provider<OwnerRestaurantActions>(
  (ref) => const OwnerRestaurantActions(),
);
