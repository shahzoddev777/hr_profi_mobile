import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification.dart';
import '../repositories/notification_repository.dart';

class GetNotifications implements UseCase<List<AppNotification>, NoParams> {
  final NotificationRepository _repo;
  GetNotifications(this._repo);
  @override
  Future<List<AppNotification>> call(NoParams params) => _repo.list();
}

class MarkNotificationRead implements UseCase<void, int> {
  final NotificationRepository _repo;
  MarkNotificationRead(this._repo);
  @override
  Future<void> call(int id) => _repo.markRead(id);
}

class NotificationUseCases {
  final GetNotifications _list;
  final MarkNotificationRead _markRead;

  NotificationUseCases(NotificationRepository repo)
      : _list = GetNotifications(repo),
        _markRead = MarkNotificationRead(repo);

  Future<List<AppNotification>> list() => _list(const NoParams());
  Future<void> markRead(int id) => _markRead(id);
}
