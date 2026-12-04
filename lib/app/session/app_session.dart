import 'package:flutter/widgets.dart';

import '../../core/network/api_client.dart';
import '../../data/demo/demo_store.dart';
import '../../features/approvals/domain/usecases/approval_usecases.dart';
import '../../features/attendance/domain/usecases/attendance_usecases.dart';
import '../../features/auth/data/datasources/token_store.dart';
import '../../features/auth/domain/entities/client_meta.dart';
import '../../features/auth/domain/entities/user_profile.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/camera/domain/usecases/camera_usecases.dart';
import '../../features/checklists/domain/usecases/checklist_usecases.dart';
import '../../features/hr/domain/usecases/hr_usecases.dart';
import '../../features/library/domain/usecases/library_usecases.dart';
import '../../features/notifications/domain/usecases/notification_usecases.dart';
import '../../features/tasks/domain/usecases/task_usecases.dart';
import '../../features/team/domain/usecases/team_usecases.dart';
import '../di/dependencies.dart';

class AppSession extends ChangeNotifier {
  final TokenStore _tokens = TokenStore();

  AppDependencies? deps;
  ClientMeta meta = const ClientMeta(
      client: 'hr-profi',
      brandName: 'HR-Profi',
      tagline: "Dorixona tarmog'i uchun HR");
  UserProfile? user;
  String serverUrl = 'https://hr-profi.uz';
  bool ready = false;
  bool isDemo = false;
  int unreadNotifications = 0;
  int pendingApprovals = 0;

  Future<void> init() async {
    serverUrl = await _tokens.readServer() ?? serverUrl;
    final saved = await _tokens.readTokens();
    if (saved.access != null || saved.refresh != null) {
      final client =
          _client(serverUrl, access: saved.access, refresh: saved.refresh);
      final next = AppDependencies.api(client);
      try {
        meta = await next.auth.meta();
        user = await next.auth.restore();
        if (user != null) {
          deps = next;
          isDemo = false;
        }
      } catch (_) {}
    }
    final demo = Uri.base.queryParameters['demo'];
    if (user == null && demo != null) {
      await loginDemo(demo == 'manager' ? UserRole.manager : UserRole.employee);
    }
    ready = true;
    notifyListeners();
  }

  ApiClient _client(String url, {String? access, String? refresh}) {
    final client = ApiClient(url, accessToken: access, refreshCookie: refresh);
    client.onTokensChanged = () {
      _tokens.saveTokens(
          access: client.accessToken, refresh: client.refreshCookie);
    };
    return client;
  }

  Future<void> login(
      {required String server,
      required String username,
      required String password}) async {
    // "hr-profi.uz" deb yozilsa ham ishlasin: sxema bo'lmasa https qo'shamiz.
    var url = server.trim();
    if (url.isEmpty) url = serverUrl;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    server = url;
    final next = AppDependencies.api(_client(server));
    final nextMeta = await next.auth.meta();
    final nextUser = await next.auth.login(username, password);
    meta = nextMeta;
    user = nextUser;
    deps = next;
    isDemo = false;
    serverUrl = server;
    await _tokens.saveServer(server);
    notifyListeners();
  }

  Future<void> loginDemo(UserRole role) async {
    final next = AppDependencies.demo(DemoStore(role));
    meta = await next.auth.meta();
    user = await next.auth.login('demo', 'demo');
    deps = next;
    isDemo = true;
    notifyListeners();
  }

  Future<void> logout() async {
    // Internet yo'q yoki server xato bersa ham foydalanuvchi tizimdan chiqa olsin.
    try {
      await deps?.auth.logout();
    } catch (_) {}
    deps = null;
    user = null;
    isDemo = false;
    unreadNotifications = 0;
    pendingApprovals = 0;
    notifyListeners();
  }

  void setBadges({int? unread, int? approvals}) {
    var changed = false;
    if (unread != null && unread != unreadNotifications) {
      unreadNotifications = unread;
      changed = true;
    }
    if (approvals != null && approvals != pendingApprovals) {
      pendingApprovals = approvals;
      changed = true;
    }
    if (changed) notifyListeners();
  }
}

class SessionScope extends InheritedNotifier<AppSession> {
  const SessionScope(
      {super.key, required AppSession session, required super.child})
      : super(notifier: session);

  static AppSession of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;
  static AppSession read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}

extension SessionX on BuildContext {
  AppSession get session => SessionScope.read(this);
  AttendanceUseCases get attendance => session.deps!.attendance;
  TaskUseCases get tasks => session.deps!.tasks;
  NotificationUseCases get notifications => session.deps!.notifications;
  ChecklistUseCases get checklists => session.deps!.checklists;
  LibraryUseCases get documents => session.deps!.documents;
  TeamUseCases get team => session.deps!.team;
  ApprovalUseCases get approvals => session.deps!.approvals;
  CameraUseCases get phoneCamera => session.deps!.phoneCamera;
  HrUseCases get hr => session.deps!.hr;
}
