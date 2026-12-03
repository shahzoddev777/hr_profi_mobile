import '../entities/app_notification.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> list();
  Future<void> markRead(int id);
}
