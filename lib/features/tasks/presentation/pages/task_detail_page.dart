import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_ui.dart';
import '../../domain/entities/task.dart';

/// Topshiriq tafsiloti. Xodim: Yangi → Qabul → Jarayonda → Tekshiruvda.
/// Rahbar: Tekshiruvda → Bajarildi (yoki qayta ishlashga qaytarish).
class TaskDetailScreen extends StatefulWidget {
  final TaskItem task;
  final bool asManager;
  const TaskDetailScreen(
      {super.key, required this.task, this.asManager = false});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TaskItem _t = widget.task;
  bool _busy = false;

  Future<void> _set(TaskStatus s) async {
    setState(() => _busy = true);
    try {
      final t = await context.tasks.setStatus(_t, s);
      if (!mounted) return;
      setState(() => _t = t);
      toast(context, 'Holat: ${s.label}');
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final employeeNext =
        !widget.asManager && _t.status.index < TaskStatus.tekshiruvda.index
            ? TaskStatus.values[_t.status.index + 1]
            : null;
    final managerReview =
        widget.asManager && _t.status == TaskStatus.tekshiruvda;
    // Telefonning "orqaga" tugmasi yoki suring ham yangilangan topshiriqni
    // qaytarsin (avval faqat AppBar dagi tugma qaytarardi).
    return PopScope<TaskItem>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _t);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => Navigator.pop(context, _t)),
          title: const Text('Topshiriq'),
        ),
        body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
            children: [
              AppCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        _t.status.pill,
                        const SizedBox(width: 8),
                        Pill('${_t.priority.label} muhimlik',
                            color: _t.priority.color, icon: Icons.flag_rounded),
                      ]),
                      const SizedBox(height: 14),
                      Text(_t.title,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Tokens.ink,
                              letterSpacing: -0.4)),
                      if (_t.description != null) ...[
                        const SizedBox(height: 10),
                        Text(_t.description!,
                            style: const TextStyle(fontSize: 15))
                      ],
                      const SizedBox(height: 12),
                      const Divider(),
                      if (_t.author != null)
                        InfoRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Topshiriq bergan',
                            value: _t.author!),
                      if (_t.assignee != null)
                        InfoRow(
                            icon: Icons.badge_outlined,
                            label: "Mas'ul",
                            value: _t.assignee!),
                      if (_t.deadline != null)
                        InfoRow(
                          icon: Icons.event_outlined,
                          label: 'Muddat',
                          value: _t.overdue
                              ? '${relative(_t.deadline!)} · muddati o\'tgan'
                              : relative(_t.deadline!),
                        ),
                    ]),
              ),
              const SectionTitle('Holat zanjiri'),
              AppCard(
                child: Column(children: [
                  for (final s in TaskStatus.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(children: [
                        Icon(
                          s.index <= _t.status.index
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: s.index <= _t.status.index
                              ? s.color
                              : Tokens.line,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(s.label,
                              style: TextStyle(
                                fontWeight: s == _t.status
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: s.index <= _t.status.index
                                    ? Tokens.ink
                                    : Tokens.muted,
                              )),
                        ),
                        if (s == _t.status)
                          const Pill('Hozir', color: Tokens.ink),
                      ]),
                    ),
                ]),
              ),
            ]),
        bottomSheet: (employeeNext == null && !managerReview)
            ? null
            : Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: SafeArea(
                  top: false,
                  child: managerReview
                      ? Row(children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _busy
                                  ? null
                                  : () => _set(TaskStatus.jarayonda),
                              child: const Text('Qayta ishlashga'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: _busy
                                  ? null
                                  : () => _set(TaskStatus.bajarildi),
                              child: const Text('Qabul qilish'),
                            ),
                          ),
                        ])
                      : FilledButton.icon(
                          onPressed: _busy ? null : () => _set(employeeNext!),
                          icon: Icon(employeeNext!.icon),
                          label: Text(employeeNext.action),
                        ),
                ),
              ),
      ),
    );
  }
}
