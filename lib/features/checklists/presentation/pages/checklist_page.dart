import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/checklist.dart';

/// F44: "Mening chek-listim" — bo'lim/lavozimga biriktirilgan kunlik/haftalik ro'yxat.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Mening chek-listim')),
      body: AsyncView<List<Checklist>>(
        load: () => context.checklists.mine(),
        builder: (context, lists, reload) {
          final sending =
              <int>{}; // yuborilayotgan chek-listlar (ikki marta bosilmasin)
          return StatefulBuilder(
            builder: (context, setState) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  for (final c in lists) ...[
                    AppCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              ProgressRing(
                                value: c.progress,
                                size: 52,
                                stroke: 6,
                                color:
                                    c.progress == 1 ? Tokens.success : primary,
                                center: Text('${(c.progress * 100).round()}%',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: Tokens.ink)),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(c.title,
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                              color: Tokens.ink)),
                                      const SizedBox(height: 4),
                                      Text(
                                          '${c.period} · ${c.doneCount}/${c.items.length} bajarildi',
                                          style: const TextStyle(
                                              color: Tokens.muted)),
                                    ]),
                              ),
                              if (c.submitted)
                                const Pill('Yuborildi',
                                    color: Tokens.success,
                                    icon: Icons.check_rounded),
                            ]),
                            const SizedBox(height: 8),
                            for (final it in c.items)
                              CheckboxListTile(
                                value: it.done,
                                onChanged: c.submitted
                                    ? null
                                    : (v) =>
                                        setState(() => it.done = v ?? false),
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                title: Text(it.text,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color:
                                          it.done ? Tokens.muted : Tokens.ink,
                                      decoration: it.done
                                          ? TextDecoration.lineThrough
                                          : null,
                                    )),
                              ),
                            if (!c.submitted) ...[
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: sending.contains(c.id)
                                    ? null
                                    : () async {
                                        if (c.doneCount < c.items.length) {
                                          final ok = await _confirmPartial(
                                              context,
                                              c.items.length - c.doneCount);
                                          if (ok != true || !context.mounted) {
                                            return;
                                          }
                                        }
                                        setState(() => sending.add(c.id));
                                        try {
                                          await context.checklists.submit(c);
                                          if (context.mounted) {
                                            toast(
                                                context, 'Chek-list yuborildi');
                                          }
                                        } catch (e) {
                                          if (context.mounted) {
                                            toast(context, errorText(e),
                                                error: true);
                                          }
                                        } finally {
                                          if (context.mounted) {
                                            setState(
                                                () => sending.remove(c.id));
                                          }
                                        }
                                      },
                                child: Text(sending.contains(c.id)
                                    ? 'Yuborilmoqda…'
                                    : 'Yuborish'),
                              ),
                            ],
                          ]),
                    ),
                    const SizedBox(height: Tokens.gap),
                  ],
                ]),
          );
        },
      ),
    );
  }

  static Future<bool?> _confirmPartial(BuildContext context, int left) =>
      showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Hammasi bajarilmagan'),
          content: Text(
              '$left ta band belgilanmagan. Shu holatda yuborasizmi? Keyin o\'zgartirib bo\'lmaydi.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Bekor')),
            FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Yuborish')),
          ],
        ),
      );
}
