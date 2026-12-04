import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/hr_record.dart';
import '../../domain/entities/hr_section.dart';
import '../hr_look.dart';

/// Umumiy HR ro'yxat sahifasi: qidiruv, holat bo'yicha filtr, batafsil oyna.
class HrRecordsScreen extends StatelessWidget {
  final HrSection section;
  const HrRecordsScreen({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    final hr = context.hr;
    return Scaffold(
      appBar: AppBar(title: Text(section.title)),
      body: AsyncView<List<HrRecord>>(
        load: () => hr.records(section),
        builder: (context, items, reload) =>
            _RecordsBody(section: section, items: items, reload: reload),
      ),
    );
  }
}

class _RecordsBody extends StatefulWidget {
  final HrSection section;
  final List<HrRecord> items;
  final Future<void> Function() reload;
  const _RecordsBody(
      {required this.section, required this.items, required this.reload});

  @override
  State<_RecordsBody> createState() => _RecordsBodyState();
}

class _RecordsBodyState extends State<_RecordsBody> {
  String _query = '';
  String? _status;

  @override
  Widget build(BuildContext context) {
    final statuses = <String>{
      for (final r in widget.items)
        if (r.status != null) r.status!
    }.toList();
    // Yangilangandan keyin tanlangan holat ro'yxatda qolmagan bo'lsa — filtr bekor.
    final status = statuses.contains(_status) ? _status : null;
    final q = _query.trim().toLowerCase();
    final visible = widget.items.where((r) {
      if (status != null && r.status != status) return false;
      if (q.isEmpty) return true;
      return r.title.toLowerCase().contains(q) ||
          (r.subtitle?.toLowerCase().contains(q) ?? false);
    }).toList();

    return RefreshIndicator(
      onRefresh: widget.reload,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _Summary(section: widget.section, items: widget.items),
          const SizedBox(height: 14),
          if (widget.items.length > 3)
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Qidirish',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          if (statuses.length > 1) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _chip('Hammasi', status == null,
                      () => setState(() => _status = null)),
                  for (final s in statuses)
                    _chip(s, status == s, () => setState(() => _status = s)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (visible.isEmpty)
            AppCard(
                child: EmptyState(
                    icon: widget.section.icon,
                    title: widget.items.isEmpty
                        ? widget.section.emptyText
                        : 'Hech narsa topilmadi'))
          else
            for (final r in visible) ...[
              _RecordCard(
                  record: r,
                  section: widget.section,
                  onTap: () => showRecordDetails(context, r, widget.section)),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => onTap(),
        ),
      );
}

class _Summary extends StatelessWidget {
  final HrSection section;
  final List<HrRecord> items;
  const _Summary({required this.section, required this.items});

  @override
  Widget build(BuildContext context) {
    final withProgress = items.where((e) => e.progress != null).toList();
    final avg = withProgress.isEmpty
        ? null
        : withProgress.fold<double>(0, (a, e) => a + e.progress!) /
            withProgress.length;
    final attention = items
        .where((e) => e.tone == HrTone.warning || e.tone == HrTone.danger)
        .length;
    final c = section.color;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Tokens.radius),
        gradient: LinearGradient(
          colors: [c, Color.lerp(c, Colors.black, 0.18)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16)),
          child: Icon(section.icon, color: Colors.white),
        ),
        const SizedBox(width: 14),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${items.length} ta yozuv',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(
                attention > 0
                    ? '$attention tasi e\'tibor talab qiladi'
                    : 'Hammasi joyida',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
          ]),
        ),
        if (avg != null)
          ProgressRing(
            value: avg,
            size: 54,
            stroke: 6,
            color: Colors.white,
            track: Colors.white24,
            center: Text('${(avg * 100).round()}%',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12)),
          ),
      ]),
    );
  }
}

class _RecordCard extends StatelessWidget {
  final HrRecord record;
  final HrSection section;
  final VoidCallback onTap;
  const _RecordCard(
      {required this.record, required this.section, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = record;
    return AppCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconBadge(section.icon, color: section.color, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Tokens.ink,
                      fontSize: 15)),
              if (r.subtitle != null) ...[
                const SizedBox(height: 2),
                Text(r.subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13)),
              ],
            ]),
          ),
        ]),
        if (r.progress != null) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: r.progress,
              minHeight: 7,
              color: r.tone.color,
              backgroundColor: r.tone.color.withValues(alpha: 0.12),
            ),
          ),
        ],
        if (r.status != null || r.date != null) ...[
          const SizedBox(height: 12),
          Row(children: [
            if (r.status != null) Pill(r.status!, color: r.tone.color),
            const Spacer(),
            if (r.progress != null)
              Text('${(r.progress! * 100).round()}%',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: Tokens.ink))
            else if (r.date != null)
              Text(dmy(r.date!),
                  style: const TextStyle(fontSize: 12, color: Tokens.muted)),
          ]),
        ],
      ]),
    );
  }
}

/// Yozuv tafsilotlari — pastdan chiquvchi oyna.
void showRecordDetails(BuildContext context, HrRecord r, HrSection section) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheet) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.35,
      maxChildSize: 0.92,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(children: [
            IconBadge(section.icon, color: section.color, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Text(section.title,
                  style: TextStyle(
                      color: section.color, fontWeight: FontWeight.w700)),
            ),
            if (r.status != null) Pill(r.status!, color: r.tone.color),
          ]),
          const SizedBox(height: 16),
          Text(r.title,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Tokens.ink,
                  letterSpacing: -0.3)),
          if (r.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(r.subtitle!),
          ],
          if (r.progress != null) ...[
            const SizedBox(height: 18),
            Row(children: [
              const Text('Bajarilishi',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('${(r.progress! * 100).round()}%',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: Tokens.ink)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: r.progress,
                minHeight: 9,
                color: r.tone.color,
                backgroundColor: r.tone.color.withValues(alpha: 0.12),
              ),
            ),
          ],
          if (r.fields.isNotEmpty || r.date != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                  color: Tokens.canvas,
                  borderRadius: BorderRadius.circular(Tokens.radiusSm)),
              child: Column(children: [
                if (r.date != null)
                  InfoRow(
                      icon: Icons.event_outlined,
                      label: 'Sana',
                      value: dmy(r.date!)),
                for (final e in r.fields.entries)
                  InfoRow(
                      icon: Icons.label_outline_rounded,
                      label: e.key,
                      value: e.value),
              ]),
            ),
          ],
          if (r.body != null) ...[
            const SizedBox(height: 18),
            const Text('Tavsif',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Tokens.ink,
                    fontSize: 16)),
            const SizedBox(height: 8),
            Text(r.body!, style: const TextStyle(fontSize: 15, height: 1.55)),
          ],
          const SizedBox(height: 24),
          OutlinedButton(
              onPressed: () => Navigator.pop(sheet),
              child: const Text('Yopish')),
        ],
      ),
    ),
  );
}
