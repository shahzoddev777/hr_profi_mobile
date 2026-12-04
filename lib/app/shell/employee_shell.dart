import 'package:flutter/material.dart';

import '../../features/attendance/presentation/pages/attendance_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/attendance/presentation/pages/verify_workplace_page.dart';
import '../../features/home/presentation/pages/employee_home_page.dart';
import '../../features/tasks/presentation/pages/employee_tasks_page.dart';
import '../session/app_session.dart';
import 'app_drawer.dart';

/// Xodim profili: Asosiy · Davomat · Topshiriqlar · Tasdiq · Profil
class EmployeeShell extends StatefulWidget {
  const EmployeeShell({super.key});

  @override
  State<EmployeeShell> createState() => _EmployeeShellState();
}

class _EmployeeShellState extends State<EmployeeShell> {
  int _i = 0;

  /// Har bir tab o'z versiyasiga ega: tabga qaytilganda faqat o'sha sahifa
  /// qayta yuklanadi (masalan, bosh sahifada "Keldim" bosilgach Davomat yangilanadi).
  final _versions = List.filled(5, 0);

  @override
  void initState() {
    super.initState();
    _refreshBadges();
  }

  Future<void> _refreshBadges() async {
    final s = context.session;
    final notifications = context.notifications;
    try {
      final l = await notifications.list();
      if (mounted) s.setBadges(unread: l.where((e) => !e.read).length);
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
    final pages = [
      EmployeeHomeScreen(key: ValueKey('h${_versions[0]}'), onNavigate: go),
      AttendanceScreen(key: ValueKey('a${_versions[1]}')),
      EmployeeTasksScreen(key: ValueKey('t${_versions[2]}')),
      // Kamera/GPS faqat shu tab ochiq bo'lganda ishlaydi.
      VerifyWorkplacePage(key: ValueKey('v${_versions[3]}'), active: _i == 3),
      const ProfileScreen(),
    ];
    return Scaffold(
      drawer: AppDrawer(currentTab: _i, onTab: go),
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: go,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Asosiy'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Davomat'),
          NavigationDestination(
              icon: Icon(Icons.task_alt_outlined),
              selectedIcon: Icon(Icons.task_alt_rounded),
              label: 'Topshiriqlar'),
          NavigationDestination(
              icon: Icon(Icons.face_retouching_natural_outlined),
              selectedIcon: Icon(Icons.face_retouching_natural),
              label: 'Tasdiq'),
          NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil'),
        ],
      ),
    );
  }
}
