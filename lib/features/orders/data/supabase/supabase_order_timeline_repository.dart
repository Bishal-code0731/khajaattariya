import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/order_timeline_event.dart';
import '../../domain/repositories/order_timeline_repository.dart';

class SupabaseOrderTimelineRepository implements OrderTimelineRepository {
  @override
  Stream<List<OrderTimelineEvent>> watchTimeline(String orderId) => supabase
      .from('order_timeline')
      .stream(primaryKey: ['id'])
      .eq('order_id', orderId)
      .order('created_at', ascending: true)
      .map((data) => data.map((m) => OrderTimelineEvent.fromMap(m)).toList());

  @override
  Future<Map<String, List<OrderTimelineEvent>>> fetchTimelines(
      List<String> orderIds) async {
    final data = await supabase
        .from('order_timeline')
        .select()
        .inFilter('order_id', orderIds)
        .order('created_at', ascending: true);
    final byOrder = <String, List<OrderTimelineEvent>>{};
    for (final row in (data as List)) {
      final event = OrderTimelineEvent.fromMap(row as Map<String, dynamic>);
      (byOrder[event.orderId] ??= []).add(event);
    }
    return byOrder;
  }
}
