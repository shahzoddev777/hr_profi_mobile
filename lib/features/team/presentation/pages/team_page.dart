import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_ui.dart';
import '../../../tasks/presentation/pages/task_create_page.dart';
import '../../domain/entities/team.dart';

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  PresenceStatus? _filter;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Jamoa')),
      body: AsyncView<List<TeamMember>>(
        load: () => context.team.members(),
        builder: (context, team, reload) {
          final list = team
              .where((m) => _filter == null || m.presence == _filter)
              .where((m) =>
                  _q.isEmpty ||
                  m.fullName.toLowerCase().contains(_q) ||
                  m.branch.toLowerCase().contains(_q))
              .toList();
          final branches = <String, List<TeamMember>>{};
          for (final m in list) {
            branches.putIfAbsent(m.branch, () => []).add(m);
          }
          final filters = <PresenceStatus?>[
            null,
            PresenceStatus.atWork,
            PresenceStatus.late,
            PresenceStatus.absent,
            PresenceStatus.off
          ];
          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  TextField(
                    onChanged: (v) =>
                        setState(() => _q = v.trim().toLowerCase()),
                    decoration: const InputDecoration(
                        hintText: 'Ism yoki filial bo\'yicha qidirish',
                        prefixIcon: Icon(Icons.search_rounded)),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      for (final f in filters)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            showCheckmark: false,
                            selected: _filter == f,
                            selectedColor: primary,
                            onSelected: (_) => setState(() => _filter = f),
                            label: Text(
                                '${f?.label ?? 'Hammasi'} · ${f == null ? team.length : team.where((m) => m.presence == f).length}'),
                            labelStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color:
                                    _filter == f ? Colors.white : Tokens.ink),
                          ),
                        ),
                    ]),
                  ),
                  if (list.isEmpty)
                    const EmptyState(
                        icon: Icons.person_search_outlined,
                        title: 'Hech kim topilmadi'),
                  for (final b in branches.entries) ...[
                    SectionTitle('${b.key} · ${b.value.length}'),
                    AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(children: [
                        for (var i = 0; i < b.value.length; i++) ...[
                          if (i > 0) const Divider(indent: 72),
                          _MemberTile(member: b.value[i]),
                        ],
                      ]),
                    ),
                  ],
                ]),
          );
        },
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final TeamMember member;
  const _MemberTile({required this.member});

  @override
  Widget build(BuildContext context) {
    final m = member;
    final sub = switch (m.presence) {
      PresenceStatus.atWork => 'Keldi ${hm(m.checkIn)}',
      PresenceStatus.late => 'Keldi ${hm(m.checkIn)} · +${m.lateMinutes} daq',
      PresenceStatus.absent => 'Bugun kelmadi',
      PresenceStatus.left => 'Ketdi',
      PresenceStatus.off => 'Dam olish kuni',
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Avatar(m.initials, dot: m.presence.color),
      title: Text(m.fullName,
          style:
              const TextStyle(fontWeight: FontWeight.w700, color: Tokens.ink)),
      subtitle:
          Text('${m.position} · $sub', style: const TextStyle(fontSize: 12.5)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Tokens.muted),
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => TeamMemberScreen(member: m))),
    );
  }
}

class TeamMemberScreen extends StatelessWidget {
  final TeamMember member;
  const TeamMemberScreen({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    final m = member;
    final scoreColor = m.score >= 80
        ? Tokens.success
        : (m.score >= 50 ? Tokens.warning : Tokens.danger);
    return Scaffold(
      appBar: AppBar(title: const Text('Xodim')),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
          children: [
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                Avatar(m.initials, size: 76, dot: m.presence.color),
                const SizedBox(height: 14),
                Text(m.fullName,
                    style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: Tokens.ink,
                        letterSpacing: -0.3)),
                const SizedBox(height: 4),
                Text('${m.position} · ${m.branch}',
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Pill(m.presence.label,
                    color: m.presence.color, icon: Icons.circle),
              ]),
            ),
            const SizedBox(height: Tokens.gap),
            Row(children: [
              Expanded(
                child: AppCard(
                  child: Column(children: [
                    ProgressRing(
                      value: m.score / 100,
                      size: 64,
                      stroke: 7,
                      color: scoreColor,
                      center: Text('${m.score}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              color: Tokens.ink)),
                    ),
                    const SizedBox(height: 8),
                    const Text("Yig'ma baho",
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                  ]),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(children: [
                  _MiniStat(
                      label: 'Kechikish (oy)',
                      value: '${m.monthLateCount}',
                      color: Tokens.warning),
                  const SizedBox(height: 12),
                  _MiniStat(
                      label: 'Kelmagan (oy)',
                      value: '${m.monthAbsentCount}',
                      color: Tokens.danger),
                ]),
              ),
            ]),
            if (m.score > 0 && m.score < 50) ...[
              const SizedBox(height: Tokens.gap),
              AppCard(
                color: const Color(0xFFFEF2F2),
                child: Row(children: const [
                  IconBadge(Icons.trending_down_rounded, color: Tokens.danger),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                        "Past yig'ma baho: ketish xavfi. HR bilan suhbat rejalashtiring.",
                        style: TextStyle(
                            fontWeight: FontWeight.w700, color: Tokens.ink)),
                  ),
                ]),
              ),
            ],
            const SectionTitle("Ma'lumot"),
            AppCard(
              child: Column(children: [
                InfoRow(
                    icon: Icons.storefront_outlined,
                    label: 'Filial',
                    value: m.branch),
                InfoRow(
                    icon: Icons.work_outline_rounded,
                    label: 'Lavozim',
                    value: m.position),
                if (m.phone != null)
                  InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Telefon',
                      value: m.phone!),
                if (m.checkIn != null)
                  InfoRow(
                      icon: Icons.login_rounded,
                      label: 'Bugun keldi',
                      value: hm(m.checkIn)),
              ]),
            ),
          ]),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: SafeArea(
          top: false,
          child: FilledButton.icon(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => TaskCreateScreen(preselected: m.id))),
            icon: const Icon(Icons.add_task_rounded),
            label: const Text('Topshiriq berish'),
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _MiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(width: 10),
          Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w600))),
        ]),
      );
}
