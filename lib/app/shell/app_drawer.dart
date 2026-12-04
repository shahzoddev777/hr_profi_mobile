import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../features/camera/presentation/pages/camera_mode_page.dart';
import '../../features/checklists/presentation/pages/checklist_page.dart';
import '../../features/hr/domain/entities/hr_section.dart';
import '../../features/hr/presentation/hr_look.dart';
import '../../features/hr/presentation/pages/branches_page.dart';
import '../../features/hr/presentation/pages/hr_records_page.dart';
import '../../features/hr/presentation/pages/org_structure_page.dart';
import '../../features/library/presentation/pages/documents_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../session/app_session.dart';

/// Yon menyu: HR bo'limi modullari va xodim/rahbar bo'limlari.
/// Bosh sahifaning chap yuqorisidagi menyu tugmasi yoki ekran chetidan
/// surish bilan chapdan ochiladi.
///
/// [docked] — keng ekranda (noutbuk) menyu doimiy panel bo'lib turadi:
/// yopish tugmasi yo'q, sahifalar esa [onOpenPage] orqali kontent ichida
/// ochiladi.
class AppDrawer extends StatefulWidget {
  final int currentTab;
  final void Function(int tab) onTab;
  final bool docked;
  final Future<void> Function(WidgetBuilder page)? onOpenPage;
  const AppDrawer(
      {super.key,
      required this.currentTab,
      required this.onTab,
      this.docked = false,
      this.onOpenPage});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

/// Menyu bandi: yo tab (pastki panel), yo yangi sahifa, yo ichki ro'yxat.
class _Entry {
  final String id;
  final String title;
  final IconData icon;
  final Color? color;
  final int? tab;
  final WidgetBuilder? page;
  final List<_Entry> children;
  final int badge;
  const _Entry(this.id, this.title, this.icon,
      {this.color,
      this.tab,
      this.page,
      this.children = const [],
      this.badge = 0});
}

/// Ochilgan guruhlar menyu yopilib-ochilganda ham eslab qolinadi
/// (Drawer har yopilganda o'z holatini yo'qotadi).
final Set<String> _expandedGroups = {'structure'};

class _AppDrawerState extends State<AppDrawer> {
  Set<String> get _open => _expandedGroups;
  String? _selected;

  _Entry _hr(HrSection s) => _Entry(s.apiKey, s.title, s.icon,
      color: s.color, page: (_) => HrRecordsScreen(section: s));

  List<_Entry> _group(String id, String title, IconData icon,
      List<HrSection> sections, bool manager) {
    final kids = [
      for (final s in sections)
        if (manager || !s.managerOnly) _hr(s)
    ];
    if (kids.isEmpty) return const [];
    return [_Entry(id, title, icon, children: kids)];
  }

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final u = s.user;
    if (u == null) return const SizedBox.shrink();
    final manager = u.isManager;
    final primary = Theme.of(context).colorScheme.primary;
    final width = MediaQuery.sizeOf(context).width;

    final hrEntries = <_Entry>[
      _Entry('structure', 'Tuzilma', Icons.account_tree_outlined, children: [
        _Entry('org', 'Tashkiliy tuzilma', Icons.lan_outlined,
            page: (_) => const OrgStructureScreen()),
        _Entry('branches', 'Filiallar joylashuvi', Icons.location_on_outlined,
            page: (_) => const BranchesScreen()),
      ]),
      _hr(HrSection.strategy),
      _hr(HrSection.policies),
      _hr(HrSection.duties),
      ..._group('personnel', 'Kadr hujjatlari', Icons.folder_shared_outlined,
          [HrSection.orders, HrSection.contracts, HrSection.leaves], manager),
      ..._group(
          'recruiting',
          'Rekruting',
          Icons.person_search_outlined,
          [HrSection.vacancies, HrSection.candidates, HrSection.interviews],
          manager),
      ..._group('preboarding', 'Preboarding', Icons.rocket_launch_outlined,
          [HrSection.newcomers, HrSection.adaptation], manager),
      ..._group('growth', 'Rivojlanish', Icons.trending_up_rounded,
          [HrSection.trainings, HrSection.assessments], manager),
    ];

    final staffEntries = manager
        ? <_Entry>[
            const _Entry('team', 'Jamoa', Icons.groups_2_outlined, tab: 1),
            _Entry('approvals', 'Tasdiqlash', Icons.fact_check_outlined,
                tab: 2, badge: s.pendingApprovals),
            const _Entry('tasks', 'Topshiriqlar', Icons.assignment_outlined,
                tab: 3),
            _Entry('docs', 'Hujjatlar kutubxonasi', Icons.menu_book_outlined,
                page: (_) => const DocumentsScreen()),
            _Entry('notifications', 'Bildirishnomalar',
                Icons.notifications_none_rounded,
                badge: s.unreadNotifications,
                page: (_) => const NotificationsScreen()),
            if (s.meta.has('face_id'))
              _Entry('camera', 'Kamera rejimi', Icons.videocam_outlined,
                  page: (_) => const CameraModeScreen()),
          ]
        : <_Entry>[
            const _Entry('attendance', 'Davomat', Icons.calendar_month_outlined,
                tab: 1),
            const _Entry('tasks', 'Topshiriqlarim', Icons.task_alt_outlined,
                tab: 2),
            const _Entry('verify', 'Ish joyida tasdiqlash',
                Icons.face_retouching_natural_outlined,
                tab: 3),
            _Entry('checklist', 'Chek-list', Icons.checklist_rounded,
                page: (_) => const ChecklistScreen()),
            _Entry('docs', 'Hujjatlar kutubxonasi', Icons.menu_book_outlined,
                page: (_) => const DocumentsScreen()),
            _Entry('notifications', 'Bildirishnomalar',
                Icons.notifications_none_rounded,
                badge: s.unreadNotifications,
                page: (_) => const NotificationsScreen()),
          ];

    final content = SafeArea(
      child: Column(children: [
        _Header(
            brand: s.meta.brandName,
            isDemo: s.isDemo,
            closable: !widget.docked),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
            children: [
              _tile(
                  context,
                  _Entry('home', manager ? 'Bosh dashboard' : 'Bosh sahifa',
                      Icons.space_dashboard_outlined,
                      tab: 0),
                  primary),
              const _Label("HR BO'LIMI"),
              for (final e in hrEntries) _tile(context, e, primary),
              _Label(manager ? 'BOSHQARUV' : 'XODIMLAR'),
              for (final e in staffEntries) _tile(context, e, primary),
            ],
          ),
        ),
        const Divider(height: 1),
        _Footer(
          name: u.fullName,
          role: u.roleTitle,
          initials: u.initials,
          onProfile: () => _goTab(context, 4),
          onLogout: () => _logout(context),
        ),
      ]),
    );

    if (widget.docked) {
      return Material(
        color: Colors.white,
        child: SizedBox(width: 288, child: content),
      );
    }
    return Drawer(
      width: (width * 0.84).clamp(280.0, 380.0),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(28))),
      child: content,
    );
  }

  bool _isActive(_Entry e) {
    if (e.tab != null) return _selected == null && widget.currentTab == e.tab;
    if (e.children.isNotEmpty) return e.children.any(_isActive);
    return _selected == e.id;
  }

  Widget _tile(BuildContext context, _Entry e, Color primary,
      {bool child = false}) {
    final hasKids = e.children.isNotEmpty;
    final open = _open.contains(e.id);
    final active = _isActive(e);
    final color = e.color ?? primary;
    final row = _MenuRow(
      title: e.title,
      icon: e.icon,
      color: color,
      active: active && !hasKids,
      highlight: active && hasKids,
      compact: child,
      badge: e.badge,
      trailing: hasKids
          ? AnimatedRotation(
              turns: open ? 0.25 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.chevron_right_rounded,
                  color: Tokens.muted, size: 22))
          : null,
      onTap: () {
        if (hasKids) {
          setState(() => open ? _open.remove(e.id) : _open.add(e.id));
        } else if (e.tab != null) {
          _goTab(context, e.tab!);
        } else if (e.page != null) {
          _openPage(context, e);
        }
      },
    );
    if (!hasKids) return row;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      row,
      AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: !open
            ? const SizedBox(width: double.infinity)
            : Padding(
                padding: const EdgeInsets.only(left: 26),
                child: Container(
                  padding: const EdgeInsets.only(left: 10),
                  decoration: const BoxDecoration(
                      border: Border(
                          left: BorderSide(color: Tokens.line, width: 2))),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final c in e.children)
                          _tile(context, c, primary, child: true)
                      ]),
                ),
              ),
      ),
    ]);
  }

  void _goTab(BuildContext context, int tab) {
    setState(() => _selected = null);
    if (!widget.docked) Navigator.of(context).pop();
    widget.onTab(tab);
  }

  void _openPage(BuildContext context, _Entry e) {
    setState(() => _selected = e.id);
    final open = widget.onOpenPage;
    if (widget.docked && open != null) {
      open(e.page!).then((_) {
        if (mounted && _selected == e.id) setState(() => _selected = null);
      });
      return;
    }
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(MaterialPageRoute(builder: e.page!)).then((_) {
      if (mounted) setState(() => _selected = null);
    });
  }

  Future<void> _logout(BuildContext context) async {
    final s = context.session;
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
  }
}

class _Header extends StatelessWidget {
  final String brand;
  final bool isDemo;
  final bool closable;
  const _Header(
      {required this.brand, required this.isDemo, this.closable = true});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final words = brand
        .replaceAll('-', ' ')
        .toUpperCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) words.add('HR');
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: LinearGradient(
              colors: [primary, Color.lerp(primary, Colors.black, 0.25)!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Icon(Icons.diversity_3_rounded,
              color: Colors.white, size: 24),
        ),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(words.first,
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    height: 1,
                    color: Tokens.ink,
                    letterSpacing: 0.5)),
            if (words.length > 1)
              Text(words.skip(1).join(' '),
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      height: 1.3,
                      color: primary,
                      letterSpacing: 2)),
          ]),
        ),
        if (isDemo)
          Padding(
            padding: EdgeInsets.only(right: closable ? 0 : 8),
            child: Pill('DEMO', color: primary),
          ),
        if (closable)
          IconButton(
            tooltip: 'Yopish',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: Tokens.inkSoft),
          ),
      ]),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 6),
        child: Text(text,
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: Tokens.muted,
                letterSpacing: 1.1)),
      );
}

class _MenuRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final bool active;
  final bool highlight;
  final bool compact;
  final int badge;
  final Widget? trailing;
  final VoidCallback onTap;
  const _MenuRow({
    required this.title,
    required this.icon,
    required this.color,
    required this.active,
    required this.highlight,
    required this.compact,
    required this.badge,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = compact ? 32.0 : 38.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: active ? color.withValues(alpha: 0.10) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 8, vertical: compact ? 6 : 7),
            child: Row(children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: active ? 0.18 : 0.10),
                  borderRadius: BorderRadius.circular(size * 0.32),
                ),
                child: Icon(icon, color: color, size: size * 0.52),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: compact ? 14 : 15,
                        fontWeight: active || highlight
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: active ? color : Tokens.ink)),
              ),
              if (badge > 0)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                      color: Tokens.danger,
                      borderRadius: BorderRadius.circular(99)),
                  child: Text(badge > 99 ? '99+' : '$badge',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800)),
                ),
              if (trailing != null) trailing!,
            ]),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final String name, role, initials;
  final VoidCallback onProfile;
  final VoidCallback onLogout;
  const _Footer(
      {required this.name,
      required this.role,
      required this.initials,
      required this.onProfile,
      required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onProfile,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(children: [
                Avatar(initials, size: 40, color: primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Tokens.ink)),
                        Text(role,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: Tokens.muted)),
                      ]),
                ),
              ]),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Chiqish',
          onPressed: onLogout,
          icon: const Icon(Icons.logout_rounded, color: Tokens.danger),
        ),
      ]),
    );
  }
}
