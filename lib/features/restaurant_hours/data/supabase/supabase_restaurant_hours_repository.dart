import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/restaurant_hours_model.dart';
import '../../domain/repositories/restaurant_hours_repository.dart';

class SupabaseRestaurantHoursRepository implements RestaurantHoursRepository {
  @override
  Future<List<RestaurantHoursModel>> fetchHours(String restaurantId) async {
    final data = await supabase
        .from('restaurant_hours')
        .select()
        .eq('restaurant_id', restaurantId)
        .order('weekday', ascending: true);
    return (data as List).map((m) => RestaurantHoursModel.fromMap(m)).toList();
  }

  @override
  Future<void> saveHours(
      String restaurantId, List<RestaurantHoursModel> hours) async {
    await supabase.from('restaurant_hours').upsert(
      [
        for (final h in hours)
          {
            'restaurant_id': restaurantId,
            'weekday': h.weekday,
            'is_open': h.isOpen,
            'open_time': h.isOpen ? h.openTime : null,
            'close_time': h.isOpen ? h.closeTime : null,
          },
      ],
      onConflict: 'restaurant_id,weekday',
    );
  }

  @override
  Future<void> initDefaultHours(String restaurantId) async {
    final existing = await supabase
        .from('restaurant_hours')
        .select('id')
        .eq('restaurant_id', restaurantId);
    if ((existing as List).isNotEmpty) return;

    final rows = List.generate(
      7,
      (i) => {
        'restaurant_id': restaurantId,
        'weekday': i + 1,
        'is_open': true,
        'open_time': '09:00',
        'close_time': '22:00',
      },
    );
    await supabase.from('restaurant_hours').insert(rows);
  }
}
