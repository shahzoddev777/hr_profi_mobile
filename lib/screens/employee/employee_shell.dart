import 'package:flutter/material.dart';

import '../../core/session.dart';
import '../shared/notifications_screen.dart';
import '../shared/profile_screen.dart';
import 'attendance_screen.dart';
import 'employee_home_screen.dart';
import 'employee_tasks_screen.dart';

/// Xodim profili: Asosiy · Davomat · Topshiriqlar · Bildirishnomalar · Profil
class EmployeeShell extends StatefulWidget {
  const EmployeeShell({super.key});

  @override
  State<EmployeeShell> createState() => _EmployeeShellState();
}

class _EmployeeShellState extends State<EmployeeShell> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    context.repo.notifications().then((l) {
      if (mounted) context.session.setBadges(unread: l.where((e) => !e.read).length);
    }).catchError((_) {});
  }

  void go(int i) => setState(() => _i = i);

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final pages = [
      EmployeeHomeScreen(onNavigate: go),
      const AttendanceScreen(),
      const EmployeeTasksScreen(),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: go,
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Asosiy'),
          const NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'Davomat'),
          const NavigationDestination(icon: Icon(Icons.task_alt_outlined), selectedIcon: Icon(Icons.task_alt_rounded), label: 'Topshiriqlar'),
          NavigationDestination(
            icon: Badge(isLabelVisible: s.unreadNotifications > 0, label: Text('${s.unreadNotifications}'), child: const Icon(Icons.notifications_none_rounded)),
            selectedIcon: const Icon(Icons.notifications_rounded),
            label: 'Xabarlar',
          ),
          const NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profil'),
        ],
      ),
    );
  }
}
