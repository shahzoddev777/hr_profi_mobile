import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_ui.dart';
import '../../../team/domain/entities/team.dart';
import '../../domain/entities/task.dart';

/// F46: topshiriq berish — alohida sahifa; bir nechta mas'ul (har biriga alohida topshiriq),
/// filial bo'yicha ommaviy tanlash.
class TaskCreateScreen extends StatefulWidget {
  final int? preselected;
  const TaskCreateScreen({super.key, this.preselected});

  @override
  State<TaskCreateScreen> createState() => _TaskCreateScreenState();
}

class _TaskCreateScreenState extends State<TaskCreateScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  DateTime? _deadline = DateTime.now().add(const Duration(days: 1));
  TaskPriority _priority = TaskPriority.orta;
  late final Set<int> _assignees = {
    if (widget.preselected != null) widget.preselected!
  };
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
        context: context, initialTime: const TimeOfDay(hour: 18, minute: 0));
    if (!mounted) return;
    setState(() => _deadline =
        DateTime(d.year, d.month, d.day, t?.hour ?? 18, t?.minute ?? 0));
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty) {
      return toast(context, 'Sarlavhani kiriting', error: true);
    }
    if (_assignees.isEmpty) {
      return toast(context, "Kamida bitta mas'ul tanlang", error: true);
    }
    if (_deadline != null && _deadline!.isBefore(DateTime.now())) {
      return toast(context, "Muddat o'tib ketgan vaqt bo'lmasin", error: true);
    }
    setState(() => _busy = true);
    try {
      await context.tasks.create(
        title: _title.text.trim(),
        description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
        deadline: _deadline,
        priority: _priority,
        assigneeIds: _assignees.toList(),
      );
      if (!mounted) return;
      toast(
          context,
          _assignees.length > 1
              ? '${_assignees.length} ta xodimga topshiriq berildi'
              : 'Topshiriq berildi');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Yangi topshiriq')),
      body: AsyncView<List<TeamMember>>(
        load: () => context.team.members(),
        builder: (context, team, _) {
          final branches = <String, List<TeamMember>>{};
          for (final m in team) {
            branches.putIfAbsent(m.branch, () => []).add(m);
          }
          return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
              children: [
                TextField(
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Sarlavha')),
                const SizedBox(height: 12),
                TextField(
                    controller: _desc,
                    maxLines: 4,
                    decoration: const InputDecoration(
                        labelText: 'Tavsif (ixtiyoriy)',
                        alignLabelWithHint: true)),
                const SectionTitle('Muddat va muhimlik'),
                AppCard(
                  onTap: _pickDeadline,
                  child: Row(children: [
                    IconBadge(Icons.event_outlined, color: primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                          _deadline == null
                              ? 'Muddatsiz'
                              : '${fullDate(_deadline!)}, ${hm(_deadline)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, color: Tokens.ink)),
                    ),
                    const Icon(Icons.edit_calendar_outlined,
                        color: Tokens.muted),
                  ]),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  for (final p in TaskPriority.values)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                            right: p == TaskPriority.yuqori ? 0 : 8),
                        child: ChoiceChip(
                          showCheckmark: false,
                          selected: _priority == p,
                          selectedColor: p.color.withValues(alpha: 0.15),
                          side: BorderSide(
                              color: _priority == p ? p.color : Tokens.line),
                          onSelected: (_) => setState(() => _priority = p),
                          label: SizedBox(
                            width: double.infinity,
                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.flag_rounded,
                                      size: 16, color: p.color),
                                  const SizedBox(width: 4),
                                  Text(p.label),
                                ]),
                          ),
                          labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _priority == p ? p.color : Tokens.ink),
                        ),
                      ),
                    ),
                ]),
                SectionTitle("Mas'ullar · ${_assignees.length} tanlandi"),
                for (final b in branches.entries) ...[
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 8, 2),
                        child: Row(children: [
                          Expanded(
                              child: Text(b.key,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: Tokens.ink))),
                          TextButton(
                            onPressed: () => setState(() {
                              final ids = b.value.map((e) => e.id);
                              ids.every(_assignees.contains)
                                  ? _assignees.removeAll(ids)
                                  : _assignees.addAll(ids);
                            }),
                            child: Text(
                                b.value.every((m) => _assignees.contains(m.id))
                                    ? 'Bekor qilish'
                                    : 'Butun filial'),
                          ),
                        ]),
                      ),
                      for (final m in b.value)
                        CheckboxListTile(
                          value: _assignees.contains(m.id),
                          onChanged: (v) => setState(() => v == true
                              ? _assignees.add(m.id)
                              : _assignees.remove(m.id)),
                          secondary: Avatar(m.initials,
                              size: 38, dot: m.presence.color),
                          title: Text(m.fullName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Tokens.ink)),
                          subtitle: Text(m.position,
                              style: const TextStyle(fontSize: 12.5)),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                ],
              ]);
        },
      ),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: SafeArea(
          top: false,
          child: FilledButton.icon(
            onPressed: _busy ? null : _submit,
            icon: const Icon(Icons.send_rounded),
            label: Text(_assignees.length > 1
                ? '${_assignees.length} kishiga berish'
                : 'Topshiriq berish'),
          ),
        ),
      ),
    );
  }
}
