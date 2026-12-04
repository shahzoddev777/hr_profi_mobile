import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/org_unit.dart';

/// Filiallar joylashuvi: manzil, ish vaqti, mudir, bugungi davomat.
class BranchesScreen extends StatelessWidget {
  const BranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hr = context.hr;
    final myBranch = SessionScope.of(context).user?.branchName;
    return Scaffold(
      appBar: AppBar(title: const Text('Filiallar joylashuvi')),
      body: AsyncView<List<BranchLocation>>(
        load: hr.branches,
        builder: (context, list, reload) {
          final staff = list.fold<int>(0, (a, b) => a + b.staffCount);
          final present = list.fold<int>(0, (a, b) => a + b.presentToday);
          final sorted = [...list]
            ..sort((a, b) => (b.name == myBranch ? 1 : 0)
                .compareTo(a.name == myBranch ? 1 : 0));
          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Row(children: [
                  Expanded(
                      child: KpiTile(
                          label: 'Filiallar',
                          value: '${list.length}',
                          icon: Icons.storefront_outlined,
                          color: Tokens.info)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: KpiTile(
                          label: 'Bugun ishda',
                          value: '$present/$staff',
                          icon: Icons.how_to_reg_outlined,
                          color: Tokens.success)),
                ]),
                const SizedBox(height: Tokens.gap),
                if (list.isEmpty)
                  const AppCard(
                      child: EmptyState(
                          icon: Icons.location_off_outlined,
                          title: "Filiallar ro'yxati bo'sh"))
                else
                  for (final b in sorted) ...[
                    _BranchCard(branch: b, mine: b.name == myBranch),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BranchCard extends StatelessWidget {
  final BranchLocation branch;
  final bool mine;
  const _BranchCard({required this.branch, required this.mine});

  @override
  Widget build(BuildContext context) {
    final b = branch;
    final primary = Theme.of(context).colorScheme.primary;
    final rate = b.staffCount == 0 ? 0.0 : b.presentToday / b.staffCount;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconBadge(Icons.location_on_outlined,
              color: mine ? primary : Tokens.info, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Text(b.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Tokens.ink,
                    fontSize: 16)),
          ),
          if (mine) Pill('Mening filialim', color: primary),
        ]),
        const SizedBox(height: 12),
        _line(Icons.place_outlined, b.address),
        if (b.workHours != null) _line(Icons.schedule_rounded, b.workHours!),
        if (b.manager != null)
          _line(Icons.person_outline_rounded, 'Mudir: ${b.manager}'),
        _line(Icons.radar_rounded,
            'Davomat hududi: ${b.radiusM.round()} m radius'),
        const SizedBox(height: 12),
        Row(children: [
          const Text('Bugun ishda',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const Spacer(),
          Text('${b.presentToday} / ${b.staffCount}',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: Tokens.ink)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: rate,
            minHeight: 7,
            color: rate >= 0.8 ? Tokens.success : Tokens.warning,
            backgroundColor: Tokens.line,
          ),
        ),
        if (b.phone != null || b.lat != null) ...[
          const SizedBox(height: 14),
          Row(children: [
            if (b.phone != null)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copy(context, b.phone!, 'Telefon'),
                  icon: const Icon(Icons.call_outlined, size: 18),
                  label: const Text('Telefon'),
                ),
              ),
            if (b.phone != null && b.lat != null) const SizedBox(width: 10),
            if (b.lat != null && b.lng != null)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copy(
                      context,
                      '${b.lat!.toStringAsFixed(5)}, ${b.lng!.toStringAsFixed(5)}',
                      'Koordinata'),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Koordinata'),
                ),
              ),
          ]),
        ],
      ]),
    );
  }

  Widget _line(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 17, color: Tokens.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
        ]),
      );

  Future<void> _copy(BuildContext context, String value, String what) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) toast(context, '$what nusxalandi: $value');
  }
}
