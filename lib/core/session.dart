import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';
import 'api_repository.dart';
import 'demo_repository.dart';
import 'models.dart';
import 'repository.dart';

/// Ilova holati: qaysi server, kim kirgan, qaysi profil (xodim / rahbar).
class AppSession extends ChangeNotifier {
  HrRepository? repo;
  ClientMeta meta = const ClientMeta(client: 'hr-profi', brandName: 'HR-Profi', tagline: "Dorixona tarmog'i uchun HR");
  UserProfile? user;
  String serverUrl = 'https://hr-profi.uz';
  bool ready = false;
  int unreadNotifications = 0;
  int pendingApprovals = 0;

  static const _kServer = 'server_url', _kAccess = 'access_token', _kRefresh = 'refresh_cookie';

  // Eslatma: productionda tokenlarni flutter_secure_storage da saqlash kerak.
  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    serverUrl = p.getString(_kServer) ?? serverUrl;
    final access = p.getString(_kAccess);
    final refresh = p.getString(_kRefresh);
    if (access != null || refresh != null) {
      final r = _apiRepo(serverUrl, access: access, refresh: refresh);
      try {
        meta = await r.meta();
        user = await r.restoreSession();
        if (user != null) repo = r;
      } catch (_) {}
    }
    // Web ko'rinish uchun: ?demo=employee yoki ?demo=manager
    final demo = Uri.base.queryParameters['demo'];
    if (user == null && demo != null) {
      await loginDemo(demo == 'manager' ? UserRole.manager : UserRole.employee);
    }
    ready = true;
    notifyListeners();
  }

  ApiRepository _apiRepo(String url, {String? access, String? refresh}) {
    final client = ApiClient(url, accessToken: access, refreshCookie: refresh);
    client.onTokensChanged = () async {
      final p = await SharedPreferences.getInstance();
      client.accessToken == null ? await p.remove(_kAccess) : await p.setString(_kAccess, client.accessToken!);
      client.refreshCookie == null ? await p.remove(_kRefresh) : await p.setString(_kRefresh, client.refreshCookie!);
    };
    return ApiRepository(client);
  }

  Future<void> login({required String server, required String username, required String password}) async {
    final r = _apiRepo(server);
    meta = await r.meta();
    user = await r.login(username, password);
    repo = r;
    serverUrl = server;
    (await SharedPreferences.getInstance()).setString(_kServer, server);
    notifyListeners();
  }

  Future<void> loginDemo(UserRole role) async {
    final r = DemoRepository(role);
    meta = await r.meta();
    user = await r.login('demo', 'demo');
    repo = r;
    notifyListeners();
  }

  Future<void> logout() async {
    await repo?.logout();
    repo = null;
    user = null;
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
  const SessionScope({super.key, required AppSession session, required super.child}) : super(notifier: session);

  static AppSession of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;
  static AppSession read(BuildContext context) => context.getInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}

extension SessionX on BuildContext {
  AppSession get session => SessionScope.read(this);
  HrRepository get repo => SessionScope.read(this).repo!;
}
