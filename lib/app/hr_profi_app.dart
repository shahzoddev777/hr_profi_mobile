import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/domain/entities/user_role.dart';
import '../features/auth/presentation/client_meta_colors.dart';
import '../features/auth/presentation/pages/login_page.dart';
import 'session/app_session.dart';
import 'shell/employee_shell.dart';
import 'shell/manager_shell.dart';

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
      // Web/noutbukda gorizontal ro'yxatlarni (filtr chiplari) sichqoncha
      // bilan ham surish mumkin bo'lsin.
      scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      }),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(key: ValueKey(s.user?.id ?? -1), child: home),
      ),
    );
  }
}
