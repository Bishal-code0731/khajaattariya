import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/payout_models.dart';
import '../../domain/payouts_repository.dart';

class SupabasePayoutsRepository implements PayoutsRepository {
  SupabasePayoutsRepository([SupabaseClient? client])
      : _client = client ?? supabase;

  final SupabaseClient _client;

  List<Map<String, dynamic>> _rows(Object? data) => data is List
      ? data.map((e) => Map<String, dynamic>.from(e as Map)).toList()
      : const [];

  @override
  Future<PayoutSummary> restaurantSummary(String restaurantId) async {
    final data = await _client.rpc('restaurant_payout_summary',
        params: {'p_restaurant_id': restaurantId});
    if (data is! Map) return PayoutSummary.empty;
    return PayoutSummary.fromMap(Map<String, dynamic>.from(data));
  }

  @override
  Future<List<RestaurantPayout>> payouts({String? restaurantId}) async {
    var query =
        _client.from('restaurant_payouts').select('*, restaurants(name)');
    if (restaurantId != null) query = query.eq('restaurant_id', restaurantId);
    final data = await query.order('created_at', ascending: false).limit(100);
    return _rows(data).map(RestaurantPayout.fromMap).toList();
  }

  @override
  Future<List<UnsettledRestaurant>> unsettledRestaurants() async =>
      _rows(await _client.rpc('admin_unsettled_restaurants'))
          .map(UnsettledRestaurant.fromMap)
          .toList();

  @override
  Future<List<UnpaidRider>> unpaidRiders() async =>
      _rows(await _client.rpc('admin_unpaid_rider_earnings'))
          .map(UnpaidRider.fromMap)
          .toList();

  @override
  Future<void> createRestaurantPayout(String restaurantId) =>
      _client.rpc('admin_create_restaurant_payout',
          params: {'p_restaurant_id': restaurantId});

  @override
  Future<void> markRestaurantPayoutPaid(String payoutId, String? reference) =>
      _client.rpc('admin_mark_restaurant_payout_paid',
          params: {'p_payout_id': payoutId, 'p_reference': reference});

  @override
  Future<void> payRider(String riderId, String? reference,
          {required double expectedAmount}) =>
      _client.rpc('admin_pay_rider_earnings', params: {
        'p_rider_id': riderId,
        'p_reference': reference,
        'p_expected': expectedAmount,
      });
}
