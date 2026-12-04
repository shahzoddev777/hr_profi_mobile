import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_ui.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/pages/task_create_page.dart';
import '../../../team/domain/entities/team.dart';
import '../../../team/presentation/pages/team_page.dart';

class _DashData {
  final TeamSummary summary;
  final List<TeamMember> team;
  final List<TaskItem> tasks;
  _DashData(this.summary, this.team, this.tasks);
}

class ManagerDashboardScreen extends StatelessWidget {
  final void Function(int) onNavigate;
  const ManagerDashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final team = context.team;
    final tasks = context.tasks;
    return AsyncView<_DashData>(
      load: () async => _DashData(
          await team.summary(), await team.members(), await tasks.assigned()),
      builder: (context, d, reload) =>
          RefreshIndicator(onRefresh: reload, child: _body(context, d, reload)),
    );
  }

  Widget _body(
      BuildContext context, _DashData d, Future<void> Function() reload) {
    final s = SessionScope.of(context);
    final u = s.user!;
    final primary = Theme.of(context).colorScheme.primary;
    final sm = d.summary;
    final now = DateTime.now();
    final problems = d.team
        .where((m) =>
            m.presence == PresenceStatus.absent ||
            m.presence == PresenceStatus.late)
        .toList();
    final byStatus = {
      for (final st in TaskStatus.values)
        st: d.tasks.where((t) => t.status == st).length
    };
    final week = sm.weekAttendancePct;
    final weekLabels = [
      for (var i = week.length - 1; i >= 0; i--)
        weekdaysShort[now.subtract(Duration(days: i)).weekday - 1]
    ];

    return ListView(padding: EdgeInsets.zero, children: [
      HeroHeader(
        color: primary,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const MenuHeaderButton(),
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(17)),
              child: Avatar(u.initials, size: 46, color: primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${greeting()},',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13)),
                    Text(u.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text('${u.roleTitle} · ${u.managedBranches.length} filial',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 13)),
                  ]),
            ),
            const SizedBox(width: 8),
            HeaderIconButton(
              icon: Icons.notifications_none_rounded,
              tooltip: 'Bildirishnomalar',
              badge: s.unreadNotifications,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NotificationsScreen())),
            ),
          ]),
          const SizedBox(height: 22),
          Row(children: [
            ProgressRing(
              value: sm.attendanceRate,
              size: 92,
              stroke: 10,
              color: Colors.white,
              track: Colors.white24,
              center: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${(sm.attendanceRate * 100).round()}%',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900)),
                const Text('davomat',
                    style: TextStyle(color: Colors.white70, fontSize: 11)),
              ]),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bugun, ${dayMonth(now)}',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('${sm.atWork + sm.late} / ${sm.expected} xodim ishda',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            height: 1.2)),
                    const SizedBox(height: 4),
                    Text('${sm.off} kishi dam olishda',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 13)),
                  ]),
            ),
          ]),
          const SizedBox(height: 36),
        ]),
      ),
      Transform.translate(
        offset: const Offset(0, -34),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LayoutBuilder(
              builder: (context, c) {
                // Keng ekranda 4 ta KPI bir qatorda: kartalar cho'zilib,
                // ikonkalar va raqamlar haddan katta ko'rinmasin.
                final cols = c.maxWidth >= 640 ? 4 : 2;
                return GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: cols == 4 ? 1.35 : 1.25,
                  children: [
                    KpiTile(
                        label: 'Ishda',
                        value: '${sm.atWork}',
                        icon: Icons.how_to_reg_rounded,
                        color: Tokens.success,
                        onTap: () => onNavigate(1)),
                    KpiTile(
                        label: 'Kechikkan',
                        value: '${sm.late}',
                        icon: Icons.timer_outlined,
                        color: Tokens.warning,
                        onTap: () => onNavigate(1)),
                    KpiTile(
                        label: 'Kelmagan',
                        value: '${sm.absent}',
                        icon: Icons.person_off_outlined,
                        color: Tokens.danger,
                        onTap: () => onNavigate(1)),
                    KpiTile(
                        label: 'Tasdiq kutmoqda',
                        value: '${sm.pendingApprovals}',
                        icon: Icons.fact_check_outlined,
                        color: Tokens.info,
                        onTap: () => onNavigate(2)),
                  ],
                );
              },
            ),
            const SizedBox(height: Tokens.gap),
            Row(children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.add_task_rounded,
                  label: 'Topshiriq berish',
                  color: primary,
                  onTap: () async {
                    final ok = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const TaskCreateScreen()));
                    if (ok == true) await reload();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: _QuickAction(
                      icon: Icons.groups_2_outlined,
                      label: 'Jamoa ro\'yxati',
                      color: Tokens.violet,
                      onTap: () => onNavigate(1))),
            ]),
            if (problems.isNotEmpty) ...[
              SectionTitle('Diqqat talab qiladi',
                  action: 'Jamoa', onAction: () => onNavigate(1)),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(children: [
                  for (var i = 0; i < problems.length; i++) ...[
                    if (i > 0) const Divider(indent: 72),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 2),
                      leading: Avatar(problems[i].initials,
                          dot: problems[i].presence.color),
                      title: Text(problems[i].fullName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, color: Tokens.ink)),
                      subtitle: Text(problems[i].branch,
                          style: const TextStyle(fontSize: 12.5)),
                      trailing: Pill(
                        problems[i].presence == PresenceStatus.late
                            ? '+${problems[i].lateMinutes} daq'
                            : 'Kelmadi',
                        color: problems[i].presence.color,
                      ),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  TeamMemberScreen(member: problems[i]))),
                    ),
                  ],
                ]),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                    'Kelmagan va kechikkanlar sababini 24 soat ichida izohlang (koordinator hisoboti, 20:00).',
                    style: TextStyle(fontSize: 12, color: Tokens.muted)),
              ),
            ],
            const SectionTitle('Haftalik davomat'),
            AppCard(
                child: week.isEmpty
                    ? const Text("Ma'lumot yo'q")
                    : MiniBars(
                        values: week, labels: weekLabels, color: primary)),
            SectionTitle('Topshiriqlar holati',
                action: 'Hammasi', onAction: () => onNavigate(3)),
            AppCard(
              child: Column(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 12,
                    child: Row(children: [
                      for (final st in TaskStatus.values)
                        if (byStatus[st]! > 0)
                          Expanded(
                              flex: byStatus[st]!,
                              child: Container(color: st.color)),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                for (final st in TaskStatus.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                              color: st.color,
                              borderRadius: BorderRadius.circular(3))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(st.label,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Tokens.ink))),
                      Text('${byStatus[st]}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, color: Tokens.ink)),
                    ]),
                  ),
                if (sm.overdueTasks > 0) ...[
                  const Divider(height: 20),
                  Row(children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Tokens.danger, size: 18),
                    const SizedBox(width: 8),
                    Text('${sm.overdueTasks} ta topshiriq muddati o\'tgan',
                        style: const TextStyle(
                            color: Tokens.danger, fontWeight: FontWeight.w700)),
                  ]),
                ],
              ]),
            ),
          ]),
        ),
      ),
    ]);
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Row(children: [
          IconBadge(icon, color: color, size: 38),
          const SizedBox(width: 10),
          Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: Tokens.ink))),
        ]),
      );
}
