import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_ui.dart';
import '../../../approvals/domain/entities/approval_request.dart';
import '../../domain/entities/attendance_day.dart';
import 'attendance_issue_page.dart';

class _AttData {
  final List<AttendanceDay> history;
  final AttendanceDay? today;
  final List<ApprovalRequest> issues;
  _AttData(this.history, this.today, this.issues);
}

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Davomat')),
      body: AsyncView<_AttData>(
        load: () {
          return Future.wait([
            context.attendance.history(),
            context.attendance.today(),
            context.attendance.myIssues()
          ]).then((v) => _AttData(v[0] as List<AttendanceDay>,
              v[1] as AttendanceDay?, v[2] as List<ApprovalRequest>));
        },
        builder: (context, d, reload) {
          final all = [if (d.today != null) d.today!, ...d.history];
          final now = DateTime.now();
          final month = all
              .where(
                  (e) => e.date.month == now.month && e.date.year == now.year)
              .toList();
          final present = month.where((e) => e.checkIn != null).length;
          final late = month.where((e) => e.isLate).length;
          final absent = month.where((e) => e.absent).length;
          final hours = month
              .fold<Duration>(Duration.zero,
                  (a, e) => a + (e.checkOut != null ? e.worked : Duration.zero))
              .inHours;

          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  AppCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Text(monthYear(now),
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Tokens.ink)),
                            const Spacer(),
                            Pill('$hours soat',
                                color: Theme.of(context).colorScheme.primary,
                                icon: Icons.timelapse_rounded),
                          ]),
                          const SizedBox(height: 14),
                          _MonthGrid(days: month),
                          const SizedBox(height: 14),
                          Wrap(spacing: 14, runSpacing: 8, children: const [
                            _Legend(color: Tokens.success, text: 'Vaqtida'),
                            _Legend(color: Tokens.warning, text: 'Kechikkan'),
                            _Legend(color: Tokens.danger, text: 'Kelmagan'),
                          ]),
                        ]),
                  ),
                  const SizedBox(height: Tokens.gap),
                  Row(children: [
                    Expanded(
                        child: KpiTile(
                            label: 'Kelgan',
                            value: '$present',
                            icon: Icons.event_available_rounded,
                            color: Tokens.success)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: KpiTile(
                            label: 'Kechikkan',
                            value: '$late',
                            icon: Icons.timer_outlined,
                            color: Tokens.warning)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: KpiTile(
                            label: 'Kelmagan',
                            value: '$absent',
                            icon: Icons.event_busy_rounded,
                            color: Tokens.danger)),
                  ]),
                  const SizedBox(height: Tokens.gap),
                  AppCard(
                    onTap: () async {
                      final ok = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AttendanceIssueForm()));
                      if (ok == true) await reload();
                    },
                    child: Row(children: [
                      const IconBadge(Icons.report_problem_outlined,
                          color: Tokens.warning),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Davomat muammosi',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: Tokens.ink,
                                      fontSize: 15)),
                              Text("Face ID / QR ishlamadimi? So'rov yuboring",
                                  style: TextStyle(fontSize: 13)),
                            ]),
                      ),
                      Icon(Icons.add_circle_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28),
                    ]),
                  ),
                  if (d.issues.isNotEmpty) ...[
                    const SectionTitle("Mening so'rovlarim"),
                    for (final i in d.issues) ...[
                      AppCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                    child: Text(i.type,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: Tokens.ink))),
                                i.status.pill,
                              ]),
                              const SizedBox(height: 4),
                              Text('${dayMonth(i.date)} · ${i.comment}',
                                  maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 14),
                              IssueChain(i.status),
                            ]),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                  const SectionTitle('Tarix'),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(children: [
                      for (var i = 0; i < all.take(14).length; i++) ...[
                        if (i > 0) const Divider(indent: 16, endIndent: 16),
                        _HistoryRow(day: all[i]),
                      ],
                    ]),
                  ),
                ]),
          );
        },
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;
  const _Legend({required this.color, required this.text});

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(text,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ]);
}

class _MonthGrid extends StatelessWidget {
  final List<AttendanceDay> days;
  const _MonthGrid({required this.days});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final count = DateTime(now.year, now.month + 1, 0).day;
    final offset = first.weekday - 1;
    final primary = Theme.of(context).colorScheme.primary;
    return Column(children: [
      Row(children: [
        for (final w in weekdaysShort)
          Expanded(
              child: Center(
                  child: Text(w,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Tokens.muted,
                          fontWeight: FontWeight.w700)))),
      ]),
      const SizedBox(height: 8),
      GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: [
          for (var i = 0; i < offset; i++) const SizedBox(),
          for (var day = 1; day <= count; day++)
            Builder(builder: (_) {
              final date = DateTime(now.year, now.month, day);
              final rec = days.where((e) => sameDay(e.date, date)).firstOrNull;
              final isToday = sameDay(date, now);
              Color? bg;
              if (rec != null) {
                bg = rec.absent
                    ? Tokens.danger
                    : (rec.isLate ? Tokens.warning : Tokens.success);
              }
              return Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg?.withValues(alpha: 0.15) ??
                      (date.isAfter(now) ? Colors.transparent : Tokens.canvas),
                  borderRadius: BorderRadius.circular(10),
                  border: isToday ? Border.all(color: primary, width: 2) : null,
                ),
                child: Text('$day',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: bg ??
                          (date.isAfter(now) ? Tokens.muted : Tokens.inkSoft),
                    )),
              );
            }),
        ],
      ),
    ]);
  }
}

class _HistoryRow extends StatelessWidget {
  final AttendanceDay day;
  const _HistoryRow({required this.day});

  @override
  Widget build(BuildContext context) {
    final color = day.absent
        ? Tokens.danger
        : (day.isLate ? Tokens.warning : Tokens.success);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Container(
          width: 46,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12)),
          child: Column(children: [
            Text('${day.date.day}',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: color,
                    height: 1.1)),
            Text(weekdaysShort[day.date.weekday - 1],
                style: TextStyle(
                    fontSize: 11, color: color, fontWeight: FontWeight.w700)),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: day.absent
              ? const Text('Kelmagan',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: Tokens.danger))
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${hm(day.checkIn)} — ${hm(day.checkOut)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, color: Tokens.ink)),
                  Text(day.shift ?? '',
                      style:
                          const TextStyle(fontSize: 12, color: Tokens.muted)),
                ]),
        ),
        if (day.isLate)
          Pill('+${day.lateMinutes} daq', color: Tokens.warning)
        else if (!day.absent)
          Text(duration(day.worked),
              style: const TextStyle(fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
