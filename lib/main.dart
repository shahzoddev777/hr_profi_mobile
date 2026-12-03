import 'package:flutter/material.dart';

import 'app/hr_profi_app.dart';
import 'app/session/app_session.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final session = AppSession()..init();
  runApp(SessionScope(session: session, child: const HrProfiApp()));
}
