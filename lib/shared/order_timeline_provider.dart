import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/orders/data/supabase/supabase_order_timeline_repository.dart';
import '../features/orders/domain/models/order_timeline_event.dart';
import '../features/orders/domain/repositories/order_timeline_repository.dart';

export '../features/orders/domain/models/order_timeline_event.dart';

final orderTimelineRepositoryProvider = Provider<OrderTimelineRepository>(
    (ref) => SupabaseOrderTimelineRepository());

final orderTimelineProvider = StreamProvider.autoDispose
    .family<List<OrderTimelineEvent>, String>((ref, orderId) {
  return ref.watch(orderTimelineRepositoryProvider).watchTimeline(orderId);
});

final orderTimelinesBatchProvider = FutureProvider.autoDispose
    .family<Map<String, List<OrderTimelineEvent>>, List<String>>(
        (ref, orderIds) async {
  if (orderIds.isEmpty) return {};
  return ref.read(orderTimelineRepositoryProvider).fetchTimelines(orderIds);
});
