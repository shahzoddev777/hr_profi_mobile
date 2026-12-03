import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationDataSource _source;
  NotificationRepositoryImpl(this._source);

  @override
  Future<List<AppNotification>> list() => _source.list();

  @override
  Future<void> markRead(int id) => _source.markRead(id);
}
