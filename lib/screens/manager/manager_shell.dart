import 'package:flutter/material.dart';

import '../../core/session.dart';
import '../shared/profile_screen.dart';
import 'approvals_screen.dart';
import 'manager_dashboard_screen.dart';
import 'manager_tasks_screen.dart';
import 'team_screen.dart';

/// Rahbar profili: Panel · Jamoa · Tasdiqlash · Topshiriqlar · Profil
class ManagerShell extends StatefulWidget {
  const ManagerShell({super.key});

  @override
  State<ManagerShell> createState() => _ManagerShellState();
}

class _ManagerShellState extends State<ManagerShell> {
  int _i = 0;
  int _version = 0;

  @override
  void initState() {
    super.initState();
    _refreshBadges();
  }

  Future<void> _refreshBadges() async {
    final s = context.session, r = context.repo;
    try {
      final a = await r.approvals();
      final n = await r.notifications();
      if (mounted) s.setBadges(approvals: a.where((e) => e.pending).length, unread: n.where((e) => !e.read).length);
    } catch (_) {}
  }

  void go(int i) => setState(() {
        _i = i;
        _version++; // tab almashganda ma'lumot yangilansin
        _refreshBadges();
      });

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final pages = [
      ManagerDashboardScreen(key: ValueKey('d$_version'), onNavigate: go),
      TeamScreen(key: ValueKey('t$_version')),
      ApprovalsScreen(key: ValueKey('a$_version'), onChanged: _refreshBadges),
      ManagerTasksScreen(key: ValueKey('k$_version')),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: go,
        destinations: [
          const NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard_rounded), label: 'Panel'),
          const NavigationDestination(icon: Icon(Icons.groups_2_outlined), selectedIcon: Icon(Icons.groups_2_rounded), label: 'Jamoa'),
          NavigationDestination(
            icon: Badge(isLabelVisible: s.pendingApprovals > 0, label: Text('${s.pendingApprovals}'), child: const Icon(Icons.fact_check_outlined)),
            selectedIcon: const Icon(Icons.fact_check_rounded),
            label: 'Tasdiqlash',
          ),
          const NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment_rounded), label: 'Topshiriqlar'),
          const NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profil'),
        ],
      ),
    );
  }
}
