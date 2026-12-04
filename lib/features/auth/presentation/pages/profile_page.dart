import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../camera/presentation/pages/camera_mode_page.dart';
import '../../../checklists/presentation/pages/checklist_page.dart';
import '../../../library/presentation/pages/documents_page.dart';

/// Ish staji: "2 yil 3 oy", "5 oy", "1 oydan kam".
String _tenure(DateTime hired) {
  final now = DateTime.now();
  var months = (now.year - hired.year) * 12 + now.month - hired.month;
  if (now.day < hired.day) months--;
  if (months < 1) return '1 oydan kam';
  final y = months ~/ 12, m = months % 12;
  return [if (y > 0) '$y yil', if (m > 0) '$m oy'].join(' ');
}

/// Profil: xodim va rahbar uchun alohida bo'limlar bilan.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final u = s.user!;
    final primary = Theme.of(context).colorScheme.primary;
    final tenure = u.hiredAt == null ? null : _tenure(u.hiredAt!);

    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        HeroHeader(
          color: primary,
          child: Column(children: [
            Row(children: [
              Text(u.isManager ? 'Rahbar profili' : 'Xodim profili',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
              const Spacer(),
              if (s.isDemo)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(999)),
                  child: const Text('DEMO',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11)),
                ),
            ]),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(32)),
              child: Avatar(u.initials, size: 84, color: primary),
            ),
            const SizedBox(height: 14),
            Text(u.fullName,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4)),
            const SizedBox(height: 4),
            Text([u.position, u.branchName].whereType<String>().join(' · '),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(
                    u.isManager
                        ? Icons.verified_user_outlined
                        : Icons.badge_outlined,
                    color: Colors.white,
                    size: 16),
                const SizedBox(width: 6),
                Text(u.roleTitle,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ]),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (u.isManager) ...[
              Row(children: [
                Expanded(
                    child: KpiTile(
                        label: 'Jamoa',
                        value: '${u.teamSize}',
                        icon: Icons.groups_2_outlined,
                        color: primary)),
                const SizedBox(width: 12),
                Expanded(
                    child: KpiTile(
                        label: 'Filiallar',
                        value: '${u.managedBranches.length}',
                        icon: Icons.storefront_outlined,
                        color: Tokens.violet)),
              ]),
              const SectionTitle('Boshqaradigan filiallar'),
              AppCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(children: [
                  for (final b in u.managedBranches)
                    MenuTile(
                        icon: Icons.storefront_outlined,
                        color: primary,
                        title: b,
                        trailing: const SizedBox()),
                ]),
              ),
            ],
            const SectionTitle("Ma'lumotlar"),
            AppCard(
              child: Column(children: [
                if (u.employeeNo != null)
                  InfoRow(
                      icon: Icons.tag_rounded,
                      label: 'Tabel raqami',
                      value: u.employeeNo!),
                if (u.department != null)
                  InfoRow(
                      icon: Icons.apartment_outlined,
                      label: "Bo'lim",
                      value: u.department!),
                if (u.branchName != null)
                  InfoRow(
                      icon: Icons.storefront_outlined,
                      label: 'Filial',
                      value: u.branchName!),
                if (u.phone != null)
                  InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Telefon',
                      value: u.phone!),
                if (u.hiredAt != null)
                  InfoRow(
                      icon: Icons.event_available_outlined,
                      label: 'Ishga kirgan',
                      value:
                          '${dmy(u.hiredAt!)}${tenure != null ? ' · $tenure' : ''}'),
              ]),
            ),
            const SectionTitle('Bo\'limlar'),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Column(children: [
                if (!u.isManager) ...[
                  MenuTile(
                    icon: Icons.checklist_rounded,
                    color: Tokens.success,
                    title: 'Mening chek-listim',
                    subtitle: 'Kunlik va haftalik vazifalar',
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ChecklistScreen())),
                  ),
                ],
                MenuTile(
                  icon: Icons.menu_book_outlined,
                  color: Tokens.violet,
                  title: 'Hujjatlar kutubxonasi',
                  subtitle: 'Nizomlar, qoidalar, lavozim majburiyatlari',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DocumentsScreen())),
                ),
                if (u.isManager && s.meta.has('face_id'))
                  MenuTile(
                    icon: Icons.videocam_outlined,
                    color: Tokens.info,
                    title: 'Kamera rejimi',
                    subtitle: 'Telefonni filial kamerasiga ulash',
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CameraModeScreen())),
                  ),
              ]),
            ),
            const SectionTitle('Tizim'),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Column(children: [
                MenuTile(
                  icon: Icons.dns_outlined,
                  color: Tokens.inkSoft,
                  title: 'Server',
                  subtitle: s.isDemo ? 'Demo rejim' : s.serverUrl,
                  trailing: Text(
                      s.meta.version != null ? 'v${s.meta.version}' : '',
                      style: const TextStyle(color: Tokens.muted)),
                ),
                MenuTile(
                  icon: Icons.logout_rounded,
                  color: Tokens.danger,
                  title: 'Chiqish',
                  trailing: const SizedBox(),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (dialog) => AlertDialog(
                        title: const Text('Tizimdan chiqasizmi?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(dialog, false),
                              child: const Text('Bekor')),
                          FilledButton(
                              onPressed: () => Navigator.pop(dialog, true),
                              child: const Text('Chiqish')),
                        ],
                      ),
                    );
                    if (ok == true) await s.logout();
                  },
                ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}
