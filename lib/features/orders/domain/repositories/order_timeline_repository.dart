import '../models/order_timeline_event.dart';

abstract interface class OrderTimelineRepository {
  Stream<List<OrderTimelineEvent>> watchTimeline(String orderId);

  Future<Map<String, List<OrderTimelineEvent>>> fetchTimelines(
      List<String> orderIds);
}
