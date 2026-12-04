import 'package:flutter/material.dart';

import '../../features/approvals/presentation/pages/approvals_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/home/presentation/pages/manager_dashboard_page.dart';
import '../../features/tasks/presentation/pages/manager_tasks_page.dart';
import '../../features/team/presentation/pages/team_page.dart';
import '../session/app_session.dart';
import 'app_drawer.dart';

/// Rahbar profili: Panel · Jamoa · Tasdiqlash · Topshiriqlar · Profil
class ManagerShell extends StatefulWidget {
  const ManagerShell({super.key});

  @override
  State<ManagerShell> createState() => _ManagerShellState();
}

class _ManagerShellState extends State<ManagerShell> {
  int _i = 0;

  /// Faqat ochilgan tab qayta yuklanadi (avval har almashganda 4 ta sahifa
  /// birdaniga qayta so'rov yuborardi).
  final _versions = List.filled(5, 0);

  @override
  void initState() {
    super.initState();
    _refreshBadges();
  }

  Future<void> _refreshBadges() async {
    final s = context.session;
    final approvals = context.approvals;
    final notifications = context.notifications;
    try {
      final a = await approvals.list();
      final n = await notifications.list();
      if (mounted) {
        s.setBadges(
            approvals: a.where((e) => e.pending).length,
            unread: n.where((e) => !e.read).length);
      }
    } catch (_) {}
  }

  void go(int i) {
    if (i == _i) return;
    setState(() {
      _i = i;
      _versions[i]++;
    });
    _refreshBadges();
  }

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final pages = [
      ManagerDashboardScreen(key: ValueKey('d${_versions[0]}'), onNavigate: go),
      TeamScreen(key: ValueKey('t${_versions[1]}')),
      ApprovalsScreen(
          key: ValueKey('a${_versions[2]}'), onChanged: _refreshBadges),
      ManagerTasksScreen(key: ValueKey('k${_versions[3]}')),
      const ProfileScreen(),
    ];
    return Scaffold(
      endDrawer: AppDrawer(currentTab: _i, onTab: go),
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: go,
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'Panel'),
          const NavigationDestination(
              icon: Icon(Icons.groups_2_outlined),
              selectedIcon: Icon(Icons.groups_2_rounded),
              label: 'Jamoa'),
          NavigationDestination(
            icon: Badge(
                isLabelVisible: s.pendingApprovals > 0,
                label: Text('${s.pendingApprovals}'),
                child: const Icon(Icons.fact_check_outlined)),
            selectedIcon: Badge(
                isLabelVisible: s.pendingApprovals > 0,
                label: Text('${s.pendingApprovals}'),
                child: const Icon(Icons.fact_check_rounded)),
            label: 'Tasdiqlash',
          ),
          const NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: 'Topshiriqlar'),
          const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil'),
        ],
      ),
    );
  }
}
