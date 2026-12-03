import 'package:flutter/material.dart';

import 'core/models.dart';
import 'core/session.dart';
import 'screens/auth/login_screen.dart';
import 'screens/employee/employee_shell.dart';
import 'screens/manager/manager_shell.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final session = AppSession()..init();
  runApp(SessionScope(session: session, child: const HrProfiApp()));
}

class HrProfiApp extends StatelessWidget {
  const HrProfiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final Widget home;
    if (!s.ready) {
      home = const Scaffold(body: Center(child: CircularProgressIndicator()));
    } else if (s.user == null) {
      home = const LoginScreen();
    } else if (s.user!.role == UserRole.manager) {
      home = const ManagerShell();
    } else {
      home = const EmployeeShell();
    }
    return MaterialApp(
      title: s.meta.brandName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(s.meta.primary, s.meta.accent),
      home: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: KeyedSubtree(key: ValueKey(s.user?.id ?? -1), child: home)),
    );
  }
}
