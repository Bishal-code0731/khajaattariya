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
    .family<Map<String, List<OrderTimelineEvent>>, String>((ref, key) async {
  if (key.isEmpty) return {};
  return ref
      .read(orderTimelineRepositoryProvider)
      .fetchTimelines(key.split(','));
});

/// A list is never equal to a new copy of itself, so the ids are joined.
/// With a list as the key, every rebuild would load the timelines again.
String timelineKey(Iterable<String> orderIds) => orderIds.join(',');
