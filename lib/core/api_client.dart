import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'endpoints.dart';

/// Backend xatosi. Hujjatlardagi kodlar: module_disabled, license_expired (403),
/// seat_limit, batch_in_use (409), too_many_attempts, rate_limited (429).
class ApiException implements Exception {
  final int status;
  final String? code;
  final String message;
  ApiException(this.status, this.code, this.message);

  String get userMessage {
    switch (code) {
      case 'module_disabled':
        return "Bu modul sizning tarifingizda yoqilmagan.";
      case 'license_expired':
        return 'Litsenziya muddati tugagan. Administratorga murojaat qiling.';
      case 'seat_limit':
        return 'Foydalanuvchilar soni chegarasiga yetildi.';
      case 'too_many_attempts':
        return "Juda ko'p urinish. Birozdan keyin qayta urinib ko'ring.";
      case 'rate_limited':
        return "So'rovlar juda ko'p. Bir daqiqadan keyin urinib ko'ring.";
    }
    if (status == 401) return "Login yoki parol noto'g'ri, yoki sessiya tugagan.";
    if (status == 0) return "Serverga ulanib bo'lmadi. Internetni tekshiring.";
    return message;
  }

  @override
  String toString() => 'ApiException($status, $code, $message)';
}

/// HTTP klient.
/// - SECURITY.md: o'zgartiruvchi so'rovlar `X-Requested-With` sarlavhasini talab qiladi.
/// - Access token 15 daqiqa; 401 bo'lsa refresh cookie bilan yangilanib, so'rov qaytariladi.
class ApiClient {
  final String baseUrl;
  String? accessToken;
  String? refreshCookie; // "name=value" ko'rinishida
  void Function()? onTokensChanged;
  final http.Client _http;

  ApiClient(String baseUrl, {this.accessToken, this.refreshCookie, http.Client? client})
      : baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
        _http = client ?? http.Client();

  Map<String, String> _headers({bool auth = true, bool cookie = false}) => {
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        if (auth && accessToken != null) 'Authorization': 'Bearer $accessToken',
        if (cookie && refreshCookie != null) 'Cookie': refreshCookie!,
      };

  Uri _uri(String path, [Map<String, String>? q]) => Uri.parse('$baseUrl$path').replace(queryParameters: q);

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _authed(() => _http.get(_uri(path, query), headers: _headers()));

  Future<dynamic> post(String path, [Object? body]) => _authed(() =>
      _http.post(_uri(path), headers: {..._headers(), 'Content-Type': 'application/json'}, body: jsonEncode(body ?? {})));

  Future<dynamic> patch(String path, [Object? body]) => _authed(() =>
      _http.patch(_uri(path), headers: {..._headers(), 'Content-Type': 'application/json'}, body: jsonEncode(body ?? {})));

  Future<dynamic> postJpeg(String path, Uint8List bytes) => _authed(() {
        final req = http.MultipartRequest('POST', _uri(path))
          ..headers.addAll(_headers())
          ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: 'frame.jpg'));
        return req.send().then(http.Response.fromStream);
      });

  /// Login: javobdan access token va Set-Cookie dagi refresh olinadi.
  Future<dynamic> login(String login, String password) async {
    final r = await _raw(() => _http.post(_uri(Endpoints.login),
        headers: {..._headers(auth: false), 'Content-Type': 'application/json'},
        body: jsonEncode({'login': login, 'username': login, 'password': password})));
    final data = _decode(r);
    _takeTokens(r, data);
    return data;
  }

  Future<bool> refresh() async {
    if (refreshCookie == null) return false;
    try {
      final r = await _raw(() => _http.post(_uri(Endpoints.refresh), headers: _headers(auth: false, cookie: true)));
      final data = _decode(r);
      _takeTokens(r, data);
      return true;
    } on ApiException {
      return false;
    }
  }

  void clearTokens() {
    accessToken = null;
    refreshCookie = null;
    onTokensChanged?.call();
  }

  void _takeTokens(http.Response r, dynamic data) {
    if (data is Map) {
      final t = data['access_token'] ?? data['access'] ?? data['token'];
      if (t is String) accessToken = t;
    }
    final setCookie = r.headers['set-cookie'];
    if (setCookie != null) {
      final m = RegExp(r'(refresh[^=;,\s]*)=([^;,\s]+)').firstMatch(setCookie);
      if (m != null) refreshCookie = '${m.group(1)}=${m.group(2)}';
      final a = RegExp(r'(access[^=;,\s]*)=([^;,\s]+)').firstMatch(setCookie);
      if (a != null && accessToken == null) accessToken = a.group(2);
    }
    onTokensChanged?.call();
  }

  Future<dynamic> _authed(Future<http.Response> Function() fn) async {
    var r = await _raw(fn, throwOnError: false);
    if (r.statusCode == 401 && await refresh()) {
      r = await _raw(fn, throwOnError: false);
    }
    return _decode(r);
  }

  Future<http.Response> _raw(Future<http.Response> Function() fn, {bool throwOnError = true}) async {
    http.Response r;
    try {
      r = await fn().timeout(const Duration(seconds: 20));
    } catch (e) {
      throw ApiException(0, null, '$e');
    }
    if (throwOnError && r.statusCode >= 400) _decode(r);
    return r;
  }

  dynamic _decode(http.Response r) {
    dynamic data;
    if (r.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(r.bodyBytes));
      } catch (_) {
        data = r.body;
      }
    }
    if (r.statusCode >= 200 && r.statusCode < 300) return data;
    String? code;
    var msg = 'Xato ${r.statusCode}';
    if (data is Map) {
      final d = data['detail'] ?? data['error'] ?? data['code'];
      if (d is String) {
        code = d;
        msg = d;
      } else if (d is Map) {
        code = d['code']?.toString();
        msg = d['message']?.toString() ?? code ?? msg;
      }
    }
    throw ApiException(r.statusCode, code, msg);
  }
}
