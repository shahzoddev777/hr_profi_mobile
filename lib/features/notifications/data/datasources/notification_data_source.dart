import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../domain/entities/app_notification.dart';
import '../models/notification_model.dart';

abstract class NotificationDataSource {
  Future<List<AppNotification>> list();
  Future<void> markRead(int id);
}

class NotificationApiDataSource implements NotificationDataSource {
  final ApiClient api;
  NotificationApiDataSource(this.api);

  @override
  Future<List<AppNotification>> list() async =>
      asList(await api.get(Endpoints.notifications))
          .map(NotificationModel.fromJson)
          .toList();

  @override
  Future<void> markRead(int id) async {
    await api.post(Endpoints.notificationRead(id));
  }
}

class NotificationDemoDataSource implements NotificationDataSource {
  final DemoStore store;
  NotificationDemoDataSource(this.store);

  @override
  Future<List<AppNotification>> list() => store.notifications();

  @override
  Future<void> markRead(int id) => store.markRead(id);
}
