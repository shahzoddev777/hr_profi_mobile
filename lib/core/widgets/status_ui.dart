import 'package:flutter/material.dart';

import '../../features/approvals/domain/entities/approval_request.dart';
import '../../features/tasks/domain/entities/task.dart';
import '../../features/team/domain/entities/team.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

extension TaskStatusUi on TaskStatus {
  Color get color => const [
        Tokens.info,
        Tokens.violet,
        Tokens.warning,
        Color(0xFF0891B2),
        Tokens.success
      ][index];
  IconData get icon => const [
        Icons.fiber_new_rounded,
        Icons.handshake_rounded,
        Icons.autorenew_rounded,
        Icons.fact_check_rounded,
        Icons.check_circle_rounded,
      ][index];
  Widget get pill => Pill(label, color: color);
}

extension TaskPriorityUi on TaskPriority {
  Color get color => const [Tokens.muted, Tokens.warning, Tokens.danger][index];
}

extension PresenceUi on PresenceStatus {
  Color get color => const [
        Tokens.success,
        Tokens.warning,
        Tokens.danger,
        Tokens.info,
        Tokens.muted
      ][index];
}

extension IssueStatusUi on IssueStatus {
  Color get color =>
      const [Tokens.warning, Tokens.info, Tokens.success, Tokens.danger][index];
  Widget get pill => Pill(label, color: color);
}

/// F32 zanjiri: Xodim → Koordinator → HR → Tuzatildi
class IssueChain extends StatelessWidget {
  final IssueStatus status;
  const IssueChain(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      'Xodim',
      'Koordinator',
      'HR',
      status == IssueStatus.rejected ? 'Rad etildi' : 'Tuzatildi'
    ];
    final reached = switch (status) {
      IssueStatus.coordinator => 1,
      IssueStatus.hr => 2,
      IssueStatus.approved || IssueStatus.rejected => 3,
    };
    final endColor =
        status == IssueStatus.rejected ? Tokens.danger : Tokens.success;
    return Row(children: [
      for (var i = 0; i < steps.length; i++) ...[
        Column(children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < reached
                  ? (i == 3 ? endColor : Tokens.success)
                  : (i == reached ? Tokens.warning : Tokens.line),
            ),
            child: Icon(
              i < reached || (i == 3 && reached == 3)
                  ? (status == IssueStatus.rejected && i == 3
                      ? Icons.close
                      : Icons.check)
                  : Icons.more_horiz,
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(steps[i],
              style: const TextStyle(
                  fontSize: 10.5,
                  color: Tokens.inkSoft,
                  fontWeight: FontWeight.w600)),
        ]),
        if (i < steps.length - 1)
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.only(bottom: 16, left: 2, right: 2),
              color: i < reached ? Tokens.success : Tokens.line,
            ),
          ),
      ],
    ]);
  }
}
