import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/app_notification.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static (IconData, Color) _look(String group) => switch (group) {
        'task' => (Icons.task_alt_rounded, Tokens.info),
        'attendance' => (Icons.schedule_rounded, Tokens.success),
        'document' => (Icons.description_outlined, Tokens.violet),
        _ => (Icons.notifications_none_rounded, Tokens.warning),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bildirishnomalar')),
      body: AsyncView<List<AppNotification>>(
        load: () async {
          final l = await context.notifications.list();
          if (context.mounted) {
            context.session.setBadges(unread: l.where((e) => !e.read).length);
          }
          return l;
        },
        builder: (context, items, reload) {
          if (items.isEmpty) {
            return const EmptyState(
                icon: Icons.notifications_off_outlined,
                title: "Hozircha bildirishnoma yo'q");
          }
          final today =
              items.where((e) => sameDay(e.createdAt, DateTime.now())).toList();
          final older = items
              .where((e) => !sameDay(e.createdAt, DateTime.now()))
              .toList();
          final unread = items.where((e) => !e.read).length;
          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  if (unread > 0)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () async {
                          final uc = context.notifications;
                          try {
                            await Future.wait([
                              for (final n in items.where((e) => !e.read))
                                uc.markRead(n.id)
                            ]);
                          } catch (e) {
                            if (context.mounted) {
                              toast(context, errorText(e), error: true);
                            }
                          }
                          await reload();
                        },
                        icon: const Icon(Icons.done_all_rounded, size: 18),
                        label: const Text("Hammasini o'qildi qilish"),
                      ),
                    ),
                  if (today.isNotEmpty) ...[
                    const SectionTitle('Bugun'),
                    _group(context, today, reload)
                  ],
                  if (older.isNotEmpty) ...[
                    const SectionTitle('Avvalroq'),
                    _group(context, older, reload)
                  ],
                ]),
          );
        },
      ),
    );
  }

  Widget _group(BuildContext context, List<AppNotification> list,
      Future<void> Function() reload) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(children: [
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const Divider(indent: 70),
          InkWell(
            onTap: list[i].read
                ? null
                : () async {
                    try {
                      await context.notifications.markRead(list[i].id);
                    } catch (e) {
                      if (context.mounted) {
                        toast(context, errorText(e), error: true);
                      }
                    }
                    await reload();
                  },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                IconBadge(_look(list[i].group).$1,
                    color: _look(list[i].group).$2, size: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                            child: Text(list[i].title,
                                style: TextStyle(
                                    fontWeight: list[i].read
                                        ? FontWeight.w600
                                        : FontWeight.w800,
                                    color: Tokens.ink,
                                    fontSize: 15)),
                          ),
                          if (!list[i].read)
                            Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    shape: BoxShape.circle)),
                        ]),
                        if (list[i].body != null) ...[
                          const SizedBox(height: 3),
                          Text(list[i].body!)
                        ],
                        const SizedBox(height: 6),
                        Text(relative(list[i].createdAt),
                            style: const TextStyle(
                                fontSize: 12, color: Tokens.muted)),
                      ]),
                ),
              ]),
            ),
          ),
        ],
      ]),
    );
  }
}
