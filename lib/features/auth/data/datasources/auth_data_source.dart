import '../../../../core/error/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../domain/entities/client_meta.dart';
import '../../domain/entities/user_profile.dart';
import '../models/client_meta_model.dart';
import '../models/user_profile_model.dart';

abstract class AuthDataSource {
  Future<ClientMeta> meta();
  Future<UserProfile> login(String username, String password);
  Future<UserProfile?> restoreSession();
  Future<void> logout();
}

class AuthApiDataSource implements AuthDataSource {
  final ApiClient api;
  AuthApiDataSource(this.api);

  @override
  Future<ClientMeta> meta() async =>
      ClientMetaModel.fromJson(asMap(await api.get(Endpoints.meta)));

  @override
  Future<UserProfile> login(String username, String password) async {
    await api.login(username, password);
    return UserProfileModel.fromJson(asMap(await api.get(Endpoints.me)));
  }

  @override
  Future<UserProfile?> restoreSession() async {
    if (api.accessToken == null && api.refreshCookie == null) return null;
    try {
      return UserProfileModel.fromJson(asMap(await api.get(Endpoints.me)));
    } on ApiException {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await api.post(Endpoints.logout);
    } catch (_) {}
    api.clearTokens();
  }
}

class AuthDemoDataSource implements AuthDataSource {
  final DemoStore store;
  AuthDemoDataSource(this.store);

  @override
  Future<ClientMeta> meta() => store.meta();

  @override
  Future<UserProfile> login(String username, String password) =>
      store.login(username, password);

  @override
  Future<UserProfile?> restoreSession() => store.restoreSession();

  @override
  Future<void> logout() => store.logout();
}
