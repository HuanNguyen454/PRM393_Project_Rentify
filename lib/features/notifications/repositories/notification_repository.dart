import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return const PendingNotificationRepository();
});

abstract class NotificationRepository {
  Future<List<Map<String, dynamic>>> getNotifications();
  Future<void> sendNotification(Map<String, dynamic> data);
}

class PendingNotificationRepository implements NotificationRepository {
  const PendingNotificationRepository();

  @override
  Future<List<Map<String, dynamic>>> getNotifications() async {
    return [];
  }

  @override
  Future<void> sendNotification(Map<String, dynamic> data) async {}
}
