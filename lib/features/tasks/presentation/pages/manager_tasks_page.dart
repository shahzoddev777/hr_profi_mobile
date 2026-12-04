import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_ui.dart';
import '../../domain/entities/task.dart';
import '../widgets/task_card.dart';
import 'task_create_page.dart';
import 'task_detail_page.dart';

/// Rahbar bergan topshiriqlar: holat bo'yicha filtr, tekshiruvdagini qabul qilish.
class ManagerTasksScreen extends StatefulWidget {
  const ManagerTasksScreen({super.key});

  @override
  State<ManagerTasksScreen> createState() => _ManagerTasksScreenState();
}

class _ManagerTasksScreenState extends State<ManagerTasksScreen> {
  TaskStatus? _filter;
  // AsyncView faqat initState'da yuklaydi; yangi topshiriqdan keyin ro'yxat
  // yangilanishi uchun kalitni almashtiramiz.
  int _version = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bergan topshiriqlarim')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        onPressed: () async {
          final ok = await Navigator.push<bool>(context,
              MaterialPageRoute(builder: (_) => const TaskCreateScreen()));
          if (ok == true && mounted) setState(() => _version++);
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Yangi topshiriq',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: AsyncView<List<TaskItem>>(
        key: ValueKey(_version),
        load: () => context.tasks.assigned(),
        builder: (context, tasks, reload) {
          final list = tasks
              .where((t) => _filter == null || t.status == _filter)
              .toList();
          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      for (final f in <TaskStatus?>[null, ...TaskStatus.values])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            showCheckmark: false,
                            selected: _filter == f,
                            selectedColor: f?.color ??
                                Theme.of(context).colorScheme.primary,
                            onSelected: (_) => setState(() => _filter = f),
                            label: Text(
                                '${f?.label ?? 'Hammasi'} · ${f == null ? tasks.length : tasks.where((t) => t.status == f).length}'),
                            labelStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color:
                                    _filter == f ? Colors.white : Tokens.ink),
                          ),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  if (list.isEmpty)
                    const EmptyState(
                        icon: Icons.assignment_outlined,
                        title: "Topshiriq yo'q"),
                  for (final t in list) ...[
                    TaskCard(
                      task: t,
                      showAssignee: true,
                      onTap: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => TaskDetailScreen(
                                    task: t, asManager: true)));
                        await reload();
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                ]),
          );
        },
      ),
    );
  }
}
