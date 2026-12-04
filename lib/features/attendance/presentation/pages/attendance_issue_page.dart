import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_ui.dart';
import '../../../approvals/domain/entities/approval_request.dart';

/// F32: "Davomat muammosi" so'rovi — alohida sahifa (EXTENSIONS.md CRUD qoidasi: modal emas).
class AttendanceIssueForm extends StatefulWidget {
  const AttendanceIssueForm({super.key});

  @override
  State<AttendanceIssueForm> createState() => _AttendanceIssueFormState();
}

class _AttendanceIssueFormState extends State<AttendanceIssueForm> {
  static const types = [
    'Face ID ishlamadi',
    'QR kod ishlamadi',
    'Kelishni belgilashni unutdim',
    'Ketishni belgilashni unutdim',
    'Boshqa filialda ishladim',
    'Boshqa'
  ];
  String _type = types.first;
  DateTime _date = DateTime.now();
  final _comment = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_comment.text.trim().length < 5) {
      toast(context, 'Izohni batafsil yozing', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await context.attendance
          .createIssue(date: _date, type: _type, comment: _comment.text.trim());
      if (!mounted) return;
      toast(context, "So'rov koordinatorga yuborildi");
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Davomat muammosi')),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
          children: [
            const AppCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("So'rov qanday ko'rib chiqiladi",
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: Tokens.ink)),
                    SizedBox(height: 14),
                    IssueChain(IssueStatus.coordinator),
                    SizedBox(height: 8),
                    Text(
                        'Koordinator tekshiradi, HR tasdiqlaydi — davomatingiz avtomatik tuzatiladi.',
                        style: TextStyle(fontSize: 13)),
                  ]),
            ),
            const SectionTitle('Muammo turi'),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final t in types)
                ChoiceChip(
                  label: Text(t),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                  selectedColor: primary.withValues(alpha: 0.14),
                  labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _type == t ? primary : Tokens.ink),
                  showCheckmark: false,
                ),
            ]),
            const SectionTitle('Sana'),
            AppCard(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => _date = d);
              },
              child: Row(children: [
                IconBadge(Icons.event_outlined, color: primary),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(fullDate(_date),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, color: Tokens.ink))),
                const Icon(Icons.edit_calendar_outlined, color: Tokens.muted),
              ]),
            ),
            const SectionTitle('Izoh'),
            TextField(
              controller: _comment,
              maxLines: 5,
              decoration: const InputDecoration(
                  hintText: 'Nima bo\'ldi? Necha da keldingiz / ketdingiz?'),
            ),
          ]),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: SafeArea(
          top: false,
          child: FilledButton.icon(
            onPressed: _busy ? null : _submit,
            icon: const Icon(Icons.send_rounded),
            label: const Text("So'rovni yuborish"),
          ),
        ),
      ),
    );
  }
}
