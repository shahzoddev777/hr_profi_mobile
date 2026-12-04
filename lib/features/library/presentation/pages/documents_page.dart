import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/library_doc.dart';

/// F45: HR hujjatlar kutubxonasi, "tanishdim" tasdig'i.
class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hujjatlar kutubxonasi')),
      body: AsyncView<List<LibraryDoc>>(
        load: () => context.documents.list(),
        builder: (context, docs, reload) {
          final pending =
              docs.where((d) => d.requiresAck && !d.acknowledged).toList();
          final byCat = <String, List<LibraryDoc>>{};
          for (final d in docs) {
            byCat.putIfAbsent(d.category, () => []).add(d);
          }
          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  if (pending.isNotEmpty)
                    AppCard(
                      color: const Color(0xFFFFF7ED),
                      child: Row(children: [
                        const IconBadge(Icons.priority_high_rounded,
                            color: Tokens.warning),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                              '${pending.length} ta hujjat bilan tanishib, tasdiqlashingiz kerak',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Tokens.ink)),
                        ),
                      ]),
                    ),
                  for (final e in byCat.entries) ...[
                    SectionTitle(e.key),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      child: Column(children: [
                        for (var i = 0; i < e.value.length; i++) ...[
                          if (i > 0) const Divider(indent: 56),
                          MenuTile(
                            icon: Icons.description_outlined,
                            color: Tokens.violet,
                            title: e.value[i].title,
                            subtitle: 'Versiya ${e.value[i].version}',
                            trailing: e.value[i].requiresAck
                                ? (e.value[i].acknowledged
                                    ? const Pill('Tanishdim',
                                        color: Tokens.success,
                                        icon: Icons.check_rounded)
                                    : const Pill('Kutilmoqda',
                                        color: Tokens.warning))
                                : null,
                            onTap: () async {
                              await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => DocumentDetailScreen(
                                          doc: e.value[i])));
                              await reload();
                            },
                          ),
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

class DocumentDetailScreen extends StatefulWidget {
  final LibraryDoc doc;
  const DocumentDetailScreen({super.key, required this.doc});

  @override
  State<DocumentDetailScreen> createState() => _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen> {
  late LibraryDoc _d = widget.doc;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_d.category)),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
          children: [
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Pill('Versiya ${_d.version}', color: Tokens.violet),
                    const SizedBox(height: 12),
                    Text(_d.title,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Tokens.ink,
                            letterSpacing: -0.4)),
                    const SizedBox(height: 16),
                    Text(_d.body ?? "Hujjat mazmuni HR tomonidan to'ldiriladi.",
                        style: const TextStyle(
                            fontSize: 15.5, height: 1.6, color: Tokens.ink)),
                  ]),
            ),
          ]),
      bottomSheet: !_d.requiresAck
          ? null
          : Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: SafeArea(
                top: false,
                child: _d.acknowledged
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            Icon(Icons.verified_rounded, color: Tokens.success),
                            SizedBox(width: 8),
                            Text('Siz bu hujjat bilan tanishgansiz',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Tokens.success)),
                          ])
                    : FilledButton.icon(
                        onPressed: _busy
                            ? null
                            : () async {
                                setState(() => _busy = true);
                                try {
                                  final d =
                                      await context.documents.acknowledge(_d);
                                  if (mounted) setState(() => _d = d);
                                } catch (e) {
                                  if (context.mounted) {
                                    toast(context, errorText(e), error: true);
                                  }
                                } finally {
                                  if (mounted) setState(() => _busy = false);
                                }
                              },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Tanishdim, tasdiqlayman'),
                      ),
              ),
            ),
    );
  }
}
