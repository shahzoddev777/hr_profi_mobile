import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/task.dart';
import '../widgets/task_card.dart';
import 'task_detail_page.dart';

class EmployeeTasksScreen extends StatefulWidget {
  const EmployeeTasksScreen({super.key});

  @override
  State<EmployeeTasksScreen> createState() => _EmployeeTasksScreenState();
}

class _EmployeeTasksScreenState extends State<EmployeeTasksScreen> {
  int _filter = 0; // 0 faol, 1 bajarilgan, 2 hammasi

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Topshiriqlarim')),
      body: AsyncView<List<TaskItem>>(
        load: () => context.tasks.myTasks(),
        builder: (context, tasks, reload) {
          final list = tasks
              .where((t) => switch (_filter) {
                    0 => t.status != TaskStatus.bajarildi,
                    1 => t.status == TaskStatus.bajarildi,
                    _ => true,
                  })
              .toList();
          final labels = [
            'Faol (${tasks.where((t) => t.status != TaskStatus.bajarildi).length})',
            'Bajarilgan',
            'Hammasi'
          ];
          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      for (var i = 0; i < labels.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(labels[i]),
                            selected: _filter == i,
                            showCheckmark: false,
                            selectedColor: primary,
                            labelStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color:
                                    _filter == i ? Colors.white : Tokens.ink),
                            onSelected: (_) => setState(() => _filter = i),
                          ),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  if (list.isEmpty)
                    const EmptyState(
                        icon: Icons.task_alt_rounded,
                        title: "Bu yerda topshiriq yo'q")
                  else
                    for (final t in list) ...[
                      TaskCard(
                        task: t,
                        onTap: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => TaskDetailScreen(task: t)));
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
