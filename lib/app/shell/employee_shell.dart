import 'package:flutter/material.dart';

import '../../features/attendance/presentation/pages/attendance_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/home/presentation/pages/employee_home_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/tasks/presentation/pages/employee_tasks_page.dart';
import '../session/app_session.dart';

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
    context.notifications.list().then((l) {
      if (mounted)
        context.session.setBadges(unread: l.where((e) => !e.read).length);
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
          const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Asosiy'),
          const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Davomat'),
          const NavigationDestination(
              icon: Icon(Icons.task_alt_outlined),
              selectedIcon: Icon(Icons.task_alt_rounded),
              label: 'Topshiriqlar'),
          NavigationDestination(
            icon: Badge(
                isLabelVisible: s.unreadNotifications > 0,
                label: Text('${s.unreadNotifications}'),
                child: const Icon(Icons.notifications_none_rounded)),
            selectedIcon: const Icon(Icons.notifications_rounded),
            label: 'Xabarlar',
          ),
          const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil'),
        ],
      ),
    );
  }
}
