import 'package:shared_preferences/shared_preferences.dart';

class TokenStore {
  static const serverKey = 'server_url';
  static const accessKey = 'access_token';
  static const refreshKey = 'refresh_cookie';

  Future<String?> readServer() async =>
      (await SharedPreferences.getInstance()).getString(serverKey);

  Future<void> saveServer(String url) async =>
      (await SharedPreferences.getInstance()).setString(serverKey, url);

  Future<({String? access, String? refresh})> readTokens() async {
    final p = await SharedPreferences.getInstance();
    return (access: p.getString(accessKey), refresh: p.getString(refreshKey));
  }

  Future<void> saveTokens({String? access, String? refresh}) async {
    final p = await SharedPreferences.getInstance();
    if (access == null) {
      await p.remove(accessKey);
    } else {
      await p.setString(accessKey, access);
    }
    if (refresh == null) {
      await p.remove(refreshKey);
    } else {
      await p.setString(refreshKey, refresh);
    }
  }
}
