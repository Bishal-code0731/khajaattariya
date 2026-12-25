import '../models/notification_model.dart';

abstract interface class NotificationRepository {
  Stream<List<NotificationModel>> watchNotifications(String userId);

  Future<void> markRead(String notificationId);

  Future<void> markAllRead(String userId);

  Future<void> deleteNotification(String notificationId);
}
