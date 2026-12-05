import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/backend/supabase/supabase_client.dart';
import '../data/supabase/supabase_payouts_repository.dart';
import '../domain/payout_models.dart';
import '../domain/payouts_repository.dart';

part 'payouts_providers.g.dart';

@riverpod
PayoutsRepository payoutsRepository(Ref ref) =>
    SupabasePayoutsRepository(supabase);

@riverpod
Future<PayoutSummary> restaurantPayoutSummary(Ref ref, String restaurantId) =>
    ref.watch(payoutsRepositoryProvider).restaurantSummary(restaurantId);

@riverpod
Future<List<RestaurantPayout>> restaurantPayouts(
        Ref ref, String? restaurantId) =>
    ref.watch(payoutsRepositoryProvider).payouts(restaurantId: restaurantId);

@riverpod
Future<List<UnsettledRestaurant>> unsettledRestaurants(Ref ref) =>
    ref.watch(payoutsRepositoryProvider).unsettledRestaurants();

@riverpod
Future<List<UnpaidRider>> unpaidRiders(Ref ref) =>
    ref.watch(payoutsRepositoryProvider).unpaidRiders();
