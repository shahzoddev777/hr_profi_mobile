import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/org_unit.dart';

/// Tashkiliy tuzilma: bo'linmalar daraxti, rahbarlar va xodimlar soni.
class OrgStructureScreen extends StatelessWidget {
  const OrgStructureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hr = context.hr;
    return Scaffold(
      appBar: AppBar(title: const Text('Tashkiliy tuzilma')),
      body: AsyncView<OrgUnit>(
        load: hr.structure,
        builder: (context, root, reload) {
          final primary = Theme.of(context).colorScheme.primary;
          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Row(children: [
                  Expanded(
                      child: KpiTile(
                          label: 'Jami xodim',
                          value: '${root.totalStaff}',
                          icon: Icons.groups_2_outlined,
                          color: primary)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: KpiTile(
                          label: "Bo'linmalar",
                          value: '${_count(root) - 1}',
                          icon: Icons.account_tree_outlined,
                          color: Tokens.violet)),
                ]),
                const SizedBox(height: Tokens.gap),
                _RootCard(unit: root),
                const SizedBox(height: 12),
                for (final c in root.children) ...[
                  _UnitTile(unit: c, depth: 0),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  static int _count(OrgUnit u) =>
      1 + u.children.fold<int>(0, (a, c) => a + _count(c));
}

class _RootCard extends StatelessWidget {
  final OrgUnit unit;
  const _RootCard({required this.unit});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return HeroCard(
      color: primary,
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Avatar(_initials(unit.head ?? unit.name),
              size: 48, color: primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(unit.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800)),
            if (unit.head != null) ...[
              const SizedBox(height: 3),
              Text('${unit.head} · ${unit.headPosition ?? 'Rahbar'}',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13)),
            ],
          ]),
        ),
      ]),
    );
  }
}

class _UnitTile extends StatefulWidget {
  final OrgUnit unit;
  final int depth;
  const _UnitTile({required this.unit, required this.depth});

  @override
  State<_UnitTile> createState() => _UnitTileState();
}

class _UnitTileState extends State<_UnitTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final primary = Theme.of(context).colorScheme.primary;
    final hasChildren = u.children.isNotEmpty;
    final card = AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: hasChildren ? () => setState(() => _open = !_open) : null,
      child: Row(children: [
        IconBadge(
            widget.depth == 0
                ? Icons.apartment_rounded
                : Icons.storefront_outlined,
            color: widget.depth == 0 ? primary : Tokens.info,
            size: 40),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(u.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Tokens.ink,
                    fontSize: 15)),
            if (u.head != null)
              Text('${u.head} · ${u.headPosition ?? 'Rahbar'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13)),
          ]),
        ),
        const SizedBox(width: 8),
        Pill('${u.totalStaff}', color: Tokens.inkSoft, icon: Icons.person),
        if (hasChildren) ...[
          const SizedBox(width: 4),
          AnimatedRotation(
            turns: _open ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Icon(Icons.expand_more_rounded, color: Tokens.muted),
          ),
        ],
      ]),
    );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      card,
      AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: !_open
            ? const SizedBox(width: double.infinity)
            : Padding(
                padding: const EdgeInsets.only(left: 18, top: 10),
                child: Container(
                  padding: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(
                      border: Border(
                          left: BorderSide(
                              color: primary.withValues(alpha: 0.25),
                              width: 2))),
                  child: Column(children: [
                    for (final c in u.children) ...[
                      _UnitTile(unit: c, depth: widget.depth + 1),
                      const SizedBox(height: 8),
                    ],
                  ]),
                ),
              ),
      ),
    ]);
  }
}

String _initials(String name) {
  final p = name.trim().split(RegExp(r'\s+'));
  if (p.isEmpty || p.first.isEmpty) return '?';
  return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
}
