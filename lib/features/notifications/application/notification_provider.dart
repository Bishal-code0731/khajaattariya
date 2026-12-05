import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_logger.dart';
import '../data/supabase/supabase_notification_repository.dart';
import '../data/supabase/supabase_push_token_repository.dart';
import '../domain/models/notification_model.dart';
import '../domain/repositories/notification_repository.dart';

const _tag = 'notifications';

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => SupabaseNotificationRepository());

/// Stores this device's push token on the user's profile.
Future<void> saveFcmToken(String userId, String token) async {
  try {
    await SupabasePushTokenRepository().saveToken(userId, token);
  } catch (e) {
    // Non-fatal: push notifications just won't reach this device.
    AppLogger.warning(_tag, 'saveFcmToken failed: $e');
  }
}

final notificationsProvider = StreamProvider.autoDispose
    .family<List<NotificationModel>, String>((ref, userId) {
  return ref.watch(notificationRepositoryProvider).watchNotifications(userId);
});

final unreadCountProvider =
    Provider.autoDispose.family<AsyncValue<int>, String>((ref, userId) {
  return ref.watch(notificationsProvider(userId)).whenData(
        (list) => list.where((n) => !n.isRead).length,
      );
});

final notificationActionsProvider = Provider<NotificationActions>(
    (ref) => NotificationActions(ref.watch(notificationRepositoryProvider)));

/// Mutations on the user's own notifications.
class NotificationActions {
  NotificationActions([NotificationRepository? repository])
      : _repository = repository ?? SupabaseNotificationRepository();

  final NotificationRepository _repository;

  Future<void> markRead(String notificationId) =>
      _run('markRead', () => _repository.markRead(notificationId));

  Future<void> markAllRead(String userId) =>
      _run('markAllRead', () => _repository.markAllRead(userId));

  Future<void> deleteNotification(String notificationId) =>
      _run('delete', () => _repository.deleteNotification(notificationId));

  Future<void> _run(String action, Future<void> Function() body) async {
    try {
      await body();
    } catch (e) {
      AppLogger.warning(_tag, '$action failed: $e');
      rethrow;
    }
  }
}
