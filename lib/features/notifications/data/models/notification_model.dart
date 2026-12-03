import '../../../../core/utils/json.dart';
import '../../domain/entities/app_notification.dart';

class NotificationModel {
  static AppNotification fromJson(Map<String, dynamic> j) => AppNotification(
        id: (pick<num>(j, ['id']) ?? 0).toInt(),
        title: pick<String>(j, ['title']) ?? '',
        body: pick<String>(j, ['body', 'text']),
        createdAt: jsonDate(j['created_at']) ?? DateTime.now(),
        read: j['read'] == true || j['is_read'] == true,
        group: pick<String>(j, ['group', 'type']) ?? 'system',
      );
}
