import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_ui.dart';
import '../../domain/entities/approval_request.dart';

/// Rahbar: davomat muammolari (F32) va javob olish so'rovlari (F42) ni tasdiqlash.
class ApprovalsScreen extends StatefulWidget {
  final VoidCallback? onChanged;
  const ApprovalsScreen({super.key, this.onChanged});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen> {
  int _tab = 0; // 0 kutilmoqda, 1 ko'rib chiqilgan

  Future<void> _decide(
      ApprovalRequest r, bool approve, Future<void> Function() reload) async {
    String? comment;
    if (!approve) {
      final c = TextEditingController();
      final ok = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (ctx) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Rad etish sababi',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Tokens.ink)),
                const SizedBox(height: 14),
                TextField(
                    controller: c,
                    maxLines: 3,
                    autofocus: true,
                    decoration:
                        const InputDecoration(hintText: 'Xodimga ko\'rinadi')),
                const SizedBox(height: 14),
                FilledButton(
                    style:
                        FilledButton.styleFrom(backgroundColor: Tokens.danger),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Rad etish')),
              ]),
        ),
      );
      // Controller ni bu yerda dispose qilmaymiz: oyna yopilish animatsiyasida
      // TextField hali uni ishlatadi.
      comment = c.text.trim();
      if (ok != true) return;
      if (comment.isEmpty) {
        if (mounted) toast(context, 'Rad etish sababini yozing', error: true);
        return;
      }
    }
    try {
      if (!mounted) return;
      await context.approvals.decide(r, approve: approve, comment: comment);
      if (!mounted) return;
      toast(context, approve ? 'Tasdiqlandi' : 'Rad etildi');
      widget.onChanged?.call();
      await reload();
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Tasdiqlash')),
      body: AsyncView<List<ApprovalRequest>>(
        load: () => context.approvals.list(),
        builder: (context, all, reload) {
          final pending = all.where((a) => a.pending).toList();
          final done = all.where((a) => !a.pending).toList();
          final list = _tab == 0 ? pending : done;
          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(
                          value: 0,
                          label: Text('Kutilmoqda (${pending.length})')),
                      ButtonSegment(
                          value: 1,
                          label: Text("Ko'rib chiqilgan (${done.length})")),
                    ],
                    selected: {_tab},
                    showSelectedIcon: false,
                    onSelectionChanged: (v) => setState(() => _tab = v.first),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((s) =>
                          s.contains(WidgetState.selected)
                              ? primary
                              : Colors.white),
                      foregroundColor: WidgetStateProperty.resolveWith((s) =>
                          s.contains(WidgetState.selected)
                              ? Colors.white
                              : Tokens.ink),
                      side: const WidgetStatePropertyAll(
                          BorderSide(color: Tokens.line)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (list.isEmpty)
                    EmptyState(
                      icon: _tab == 0
                          ? Icons.task_alt_rounded
                          : Icons.inbox_outlined,
                      title: _tab == 0
                          ? "Hammasi ko'rib chiqilgan"
                          : "Hali hech narsa yo'q",
                      text: _tab == 0
                          ? "Yangi so'rovlar shu yerda paydo bo'ladi"
                          : null,
                    ),
                  for (final r in list) ...[
                    _RequestCard(
                      r: r,
                      onApprove:
                          r.pending ? () => _decide(r, true, reload) : null,
                      onReject:
                          r.pending ? () => _decide(r, false, reload) : null,
                    ),
                    const SizedBox(height: 12),
                  ],
                ]),
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final ApprovalRequest r;
  final VoidCallback? onApprove, onReject;
  const _RequestCard({required this.r, this.onApprove, this.onReject});

  @override
  Widget build(BuildContext context) {
    final isIssue = r.kind == RequestKind.attendanceIssue;
    final initials = r.employeeName
        .split(' ')
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0])
        .join()
        .toUpperCase();
    final hoursWaiting = DateTime.now().difference(r.createdAt).inHours;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Avatar(initials, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.employeeName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Tokens.ink,
                      fontSize: 15)),
              Text([r.branch, r.shift].whereType<String>().join(' · '),
                  style: const TextStyle(fontSize: 12.5)),
            ]),
          ),
          Pill(isIssue ? 'Davomat' : 'Javob olish',
              color: isIssue ? Tokens.info : Tokens.violet,
              icon:
                  isIssue ? Icons.schedule_rounded : Icons.event_busy_rounded),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Tokens.canvas, borderRadius: BorderRadius.circular(12)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(r.type,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, color: Tokens.ink))),
              Text(dayMonth(r.date),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: Tokens.inkSoft)),
            ]),
            const SizedBox(height: 6),
            Text(r.comment, style: const TextStyle(color: Tokens.ink)),
          ]),
        ),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.schedule_rounded, size: 14, color: Tokens.muted),
          const SizedBox(width: 4),
          Text('Yuborildi: ${relative(r.createdAt)}',
              style: const TextStyle(fontSize: 12, color: Tokens.muted)),
          const Spacer(),
          // F42: 8 soatda javob berilmasa HR ga o'tadi
          if (r.pending && hoursWaiting >= 6)
            Pill(
                hoursWaiting >= 8
                    ? "HR ga o'tdi"
                    : '${8 - hoursWaiting} soat qoldi',
                color: Tokens.danger)
          else if (!r.pending)
            r.status.pill,
        ]),
        if (onApprove != null) ...[
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Tokens.danger),
                onPressed: onReject,
                icon: const Icon(Icons.close_rounded),
                label: const Text('Rad etish'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: Tokens.success),
                onPressed: onApprove,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Tasdiqlash'),
              ),
            ),
          ]),
        ],
      ]),
    );
  }
}
