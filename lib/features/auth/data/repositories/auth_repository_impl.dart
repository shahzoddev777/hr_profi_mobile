import '../../domain/entities/client_meta.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _source;
  AuthRepositoryImpl(this._source);

  @override
  Future<ClientMeta> meta() => _source.meta();

  @override
  Future<UserProfile> login(String username, String password) =>
      _source.login(username, password);

  @override
  Future<UserProfile?> restoreSession() => _source.restoreSession();

  @override
  Future<void> logout() => _source.logout();
}
