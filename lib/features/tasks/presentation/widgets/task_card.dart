import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_ui.dart';
import '../../domain/entities/task.dart';

/// Topshiriq kartasi (xodim va rahbar ro'yxatlarida).
class TaskCard extends StatelessWidget {
  final TaskItem task;
  final VoidCallback? onTap;
  final bool showAssignee;
  const TaskCard(
      {super.key, required this.task, this.onTap, this.showAssignee = false});

  @override
  Widget build(BuildContext context) {
    final t = task;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(
            width: 4,
            height: 52,
            decoration: BoxDecoration(
                color: t.priority.color,
                borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Tokens.ink,
                    fontSize: 15)),
            const SizedBox(height: 6),
            Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  t.status.pill,
                  if (t.deadline != null)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.schedule_rounded,
                          size: 14,
                          color: t.overdue ? Tokens.danger : Tokens.muted),
                      const SizedBox(width: 3),
                      Text(relative(t.deadline!),
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: t.overdue ? Tokens.danger : Tokens.muted)),
                    ]),
                  if (showAssignee && t.assignee != null)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.person_outline_rounded,
                          size: 14, color: Tokens.muted),
                      const SizedBox(width: 3),
                      Text(t.assignee!,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Tokens.muted)),
                    ]),
                ]),
          ]),
        ),
        const Icon(Icons.chevron_right_rounded, color: Tokens.muted),
      ]),
    );
  }
}
