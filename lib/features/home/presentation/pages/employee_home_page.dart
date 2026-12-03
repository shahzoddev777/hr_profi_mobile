import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../attendance/domain/entities/attendance_day.dart';
import '../../../attendance/presentation/attendance_actions.dart';
import '../../../checklists/domain/entities/checklist.dart';
import '../../../checklists/presentation/pages/checklist_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../../library/domain/entities/library_doc.dart';
import '../../../library/presentation/pages/documents_page.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/pages/task_detail_page.dart';
import '../../../tasks/presentation/widgets/task_card.dart';

class _HomeData {
  final AttendanceDay? today;
  final List<AttendanceDay> history;
  final List<TaskItem> tasks;
  final List<Checklist> checklists;
  final List<LibraryDoc> docs;
  _HomeData(this.today, this.history, this.tasks, this.checklists, this.docs);
}

class EmployeeHomeScreen extends StatelessWidget {
  final void Function(int tab) onNavigate;
  const EmployeeHomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final attendance = context.attendance;
    final tasks = context.tasks;
    final checklists = context.checklists;
    final documents = context.documents;
    return AsyncView<_HomeData>(
      load: () async => _HomeData(
        await attendance.today(),
        await attendance.history(),
        await tasks.myTasks(),
        await checklists.mine(),
        await documents.list(),
      ),
      builder: (context, d, reload) => RefreshIndicator(
          onRefresh: reload,
          child: _HomeBody(data: d, reload: reload, onNavigate: onNavigate)),
    );
  }
}

class _HomeBody extends StatefulWidget {
  final _HomeData data;
  final Future<void> Function() reload;
  final void Function(int) onNavigate;
  const _HomeBody(
      {required this.data, required this.reload, required this.onNavigate});

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  late AttendanceDay? _today = widget.data.today;
  Timer? _tick;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant _HomeBody old) {
    super.didUpdateWidget(old);
    _today = widget.data.today;
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _mark(bool checkIn) async {
    setState(() => _busy = true);
    final r = await markAttendance(context, checkIn: checkIn);
    if (mounted) {
      setState(() {
        _busy = false;
        if (r != null) _today = r;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final u = s.user!;
    final primary = Theme.of(context).colorScheme.primary;
    final d = widget.data;
    final now = DateTime.now();
    final month = d.history.where((e) => e.date.month == now.month);
    final present = month.where((e) => e.checkIn != null).length;
    final lateCount = month.where((e) => e.isLate).length;
    final openTasks = d.tasks
        .where((t) => t.status != TaskStatus.bajarildi)
        .toList()
      ..sort((a, b) => (a.deadline ?? DateTime(2100))
          .compareTo(b.deadline ?? DateTime(2100)));
    final pendingDocs =
        d.docs.where((e) => e.requiresAck && !e.acknowledged).length;
    final cl = d.checklists.isEmpty ? null : d.checklists.first;

    return ListView(padding: EdgeInsets.zero, children: [
      HeroHeader(
        color: primary,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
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
                    Text(u.fullName.split(' ').first,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                  ]),
            ),
            _HeaderIcon(
              icon: Icons.notifications_none_rounded,
              badge: s.unreadNotifications,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NotificationsScreen())),
            ),
          ]),
          const SizedBox(height: 18),
          Text(fullDate(now),
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text([u.position, u.branchName].whereType<String>().join(' · '),
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
          const SizedBox(height: 40),
        ]),
      ),
      Transform.translate(
        offset: const Offset(0, -44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _AttendanceCard(today: _today, busy: _busy, onMark: _mark),
            const SizedBox(height: Tokens.gap),
            Row(children: [
              Expanded(
                  child: _StatMini(
                      value: '$present',
                      label: 'Kelgan kun',
                      color: Tokens.success,
                      icon: Icons.event_available_rounded)),
              const SizedBox(width: 10),
              Expanded(
                  child: _StatMini(
                      value: '$lateCount',
                      label: 'Kechikish',
                      color: Tokens.warning,
                      icon: Icons.timer_outlined)),
              const SizedBox(width: 10),
              Expanded(
                  child: _StatMini(
                      value: '${openTasks.length}',
                      label: 'Topshiriq',
                      color: Tokens.info,
                      icon: Icons.task_alt_rounded)),
            ]),
            if (pendingDocs > 0) ...[
              const SizedBox(height: Tokens.gap),
              AppCard(
                color: const Color(0xFFF5F3FF),
                onTap: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DocumentsScreen()));
                  await widget.reload();
                },
                child: Row(children: [
                  const IconBadge(Icons.description_outlined,
                      color: Tokens.violet),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$pendingDocs ta hujjat bilan tanishing',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Tokens.ink)),
                          const Text('HR tasdig\'ingizni kutmoqda',
                              style: TextStyle(fontSize: 13)),
                        ]),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Tokens.violet),
                ]),
              ),
            ],
            if (cl != null) ...[
              const SectionTitle('Bugungi chek-list'),
              AppCard(
                onTap: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ChecklistScreen()));
                  await widget.reload();
                },
                child: Row(children: [
                  ProgressRing(
                    value: cl.progress,
                    size: 56,
                    stroke: 7,
                    color: Tokens.success,
                    center: Text('${cl.doneCount}/${cl.items.length}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: Tokens.ink)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cl.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Tokens.ink,
                                  fontSize: 15)),
                          const SizedBox(height: 3),
                          Text(
                              cl.submitted
                                  ? 'Yuborilgan'
                                  : '${cl.items.length - cl.doneCount} ta band qoldi',
                              style: const TextStyle(fontSize: 13)),
                        ]),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Tokens.muted),
                ]),
              ),
            ],
            SectionTitle('Topshiriqlarim',
                action: 'Hammasi', onAction: () => widget.onNavigate(2)),
            if (openTasks.isEmpty)
              const AppCard(
                  child: EmptyState(
                      icon: Icons.task_alt_rounded,
                      title: "Ochiq topshiriq yo'q"))
            else
              for (final t in openTasks.take(3)) ...[
                TaskCard(
                  task: t,
                  onTap: () async {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => TaskDetailScreen(task: t)));
                    await widget.reload();
                  },
                ),
                const SizedBox(height: 10),
              ],
          ]),
        ),
      ),
    ]);
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final int badge;
  final VoidCallback onTap;
  const _HeaderIcon(
      {required this.icon, required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Badge(
                isLabelVisible: badge > 0,
                label: Text('$badge'),
                child: Icon(icon, color: Colors.white)),
          ),
        ),
      );
}

class _AttendanceCard extends StatelessWidget {
  final AttendanceDay? today;
  final bool busy;
  final void Function(bool checkIn) onMark;
  const _AttendanceCard(
      {required this.today, required this.busy, required this.onMark});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final t = today;
    final done = t?.checkOut != null;
    final atWork = t?.atWork == true;
    final statusText = done
        ? 'Smena yakunlandi'
        : (atWork ? 'Ishdasiz' : 'Hali belgilanmagan');
    final statusColor =
        done ? Tokens.info : (atWork ? Tokens.success : Tokens.warning);

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Text('Bugungi davomat',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: Tokens.ink)),
          const Spacer(),
          Pill(statusText, color: statusColor, icon: Icons.circle),
        ]),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: _TimeBlock(
                  label: 'Keldim',
                  time: hm(t?.checkIn),
                  icon: Icons.login_rounded,
                  color: Tokens.success)),
          Container(width: 1, height: 44, color: Tokens.line),
          Expanded(
              child: _TimeBlock(
                  label: 'Ketdim',
                  time: hm(t?.checkOut),
                  icon: Icons.logout_rounded,
                  color: Tokens.info)),
          Container(width: 1, height: 44, color: Tokens.line),
          Expanded(
              child: _TimeBlock(
                  label: 'Ishladim',
                  time: t == null ? '0 daq' : duration(t.worked),
                  icon: Icons.timelapse_rounded,
                  color: primary)),
        ]),
        if (t?.isLate == true) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
                color: Tokens.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded,
                  size: 18, color: Tokens.warning),
              const SizedBox(width: 8),
              Expanded(
                  child: Text('${t!.lateMinutes} daqiqa kechikdingiz',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, color: Tokens.ink))),
            ]),
          ),
        ],
        const SizedBox(height: 18),
        if (!done)
          SizedBox(
            height: 58,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: atWork ? Tokens.ink : primary),
              onPressed: busy ? null : () => onMark(!atWork),
              icon: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: Colors.white))
                  : Icon(
                      atWork ? Icons.logout_rounded : Icons.fingerprint_rounded,
                      size: 26),
              label: Text(atWork ? 'Ketdim' : 'Keldim — belgilash'),
            ),
          )
        else
          const Center(
              child: Text("Yaxshi dam oling! Ertaga ko'rishguncha.",
                  style: TextStyle(fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  final String label, time;
  final IconData icon;
  final Color color;
  const _TimeBlock(
      {required this.label,
      required this.time,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) => Column(children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 6),
        Text(time,
            style: const TextStyle(
                fontWeight: FontWeight.w800, fontSize: 16, color: Tokens.ink)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12, color: Tokens.muted)),
      ]);
}

class _StatMini extends StatelessWidget {
  final String value, label;
  final Color color;
  final IconData icon;
  const _StatMini(
      {required this.value,
      required this.label,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 10),
          Text(value,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Tokens.ink,
                  height: 1)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  color: Tokens.inkSoft,
                  fontWeight: FontWeight.w600)),
        ]),
      );
}
