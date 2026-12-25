import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/owner_restaurant.dart';
import '../../domain/repositories/owner_restaurant_repository.dart';

class SupabaseOwnerRestaurantRepository implements OwnerRestaurantRepository {
  const SupabaseOwnerRestaurantRepository();

  @override
  Future<OwnerRestaurant?> fetchForOwner(String ownerId) async {
    final rows = await supabase
        .from('restaurants')
        .select(OwnerRestaurant.columns)
        .eq('owner_id', ownerId)
        .order('created_at', ascending: false)
        .limit(1);
    return rows.isEmpty ? null : OwnerRestaurant.fromMap(rows.first);
  }

  @override
  Future<void> setOpen(String restaurantId, bool isOpen) async {
    final updated = await supabase
        .from('restaurants')
        .update({'is_open': isOpen})
        .eq('id', restaurantId)
        .select('id');
    if (updated.isEmpty) throw StateError('restaurant row not updated');
  }

  @override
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

  @override
  Future<void> setOffer(String restaurantId, String? offer) async {
    final updated = await supabase
        .from('restaurants')
        .update({'offer': offer})
        .eq('id', restaurantId)
        .select('id');
    if (updated.isEmpty) throw StateError('restaurant row not updated');
  }

  @override
  Future<void> updateDetails(
      String restaurantId, RestaurantDetailsInput input) async {
    final updated = await supabase
        .from('restaurants')
        .update(input.toMap())
        .eq('id', restaurantId)
        .select('id');
    if (updated.isEmpty) throw StateError('restaurant row not updated');
  }

  @override
  Future<void> register({
    required String ownerId,
    required String name,
    required String cuisineType,
    String? address,
    String? phone,
    String? imageUrl,
    required int deliveryTimeMin,
    required double deliveryFee,
    double? latitude,
    double? longitude,
  }) async {
    await supabase.from('restaurants').insert({
      'owner_id': ownerId,
      'name': name,
      'cuisine_type': cuisineType,
      'address': address,
      'phone': phone,
      'image_url': imageUrl,
      'delivery_time_min': deliveryTimeMin,
      'delivery_fee': deliveryFee,
      'latitude': latitude,
      'longitude': longitude,
    });
  }
}
