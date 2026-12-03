class AppNotification {
  final int id;
  final String title;
  final String? body;
  final DateTime createdAt;
  final bool read;
  final String group;

  const AppNotification({
    required this.id,
    required this.title,
    this.body,
    required this.createdAt,
    this.read = false,
    this.group = 'system',
  });

  AppNotification markRead() => AppNotification(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      read: true,
      group: group);
}
