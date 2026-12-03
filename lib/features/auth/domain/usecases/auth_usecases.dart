import '../../../../core/usecase/usecase.dart';
import '../entities/client_meta.dart';
import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  final String username;
  final String password;
  const LoginParams(this.username, this.password);
}

class GetClientMeta implements UseCase<ClientMeta, NoParams> {
  final AuthRepository _repo;
  GetClientMeta(this._repo);
  @override
  Future<ClientMeta> call(NoParams params) => _repo.meta();
}

class LoginUser implements UseCase<UserProfile, LoginParams> {
  final AuthRepository _repo;
  LoginUser(this._repo);
  @override
  Future<UserProfile> call(LoginParams params) =>
      _repo.login(params.username, params.password);
}

class RestoreSession implements UseCase<UserProfile?, NoParams> {
  final AuthRepository _repo;
  RestoreSession(this._repo);
  @override
  Future<UserProfile?> call(NoParams params) => _repo.restoreSession();
}

class LogoutUser implements UseCase<void, NoParams> {
  final AuthRepository _repo;
  LogoutUser(this._repo);
  @override
  Future<void> call(NoParams params) => _repo.logout();
}

class AuthUseCases {
  final GetClientMeta _meta;
  final LoginUser _login;
  final RestoreSession _restore;
  final LogoutUser _logout;

  AuthUseCases(AuthRepository repo)
      : _meta = GetClientMeta(repo),
        _login = LoginUser(repo),
        _restore = RestoreSession(repo),
        _logout = LogoutUser(repo);

  Future<ClientMeta> meta() => _meta(const NoParams());
  Future<UserProfile> login(String username, String password) =>
      _login(LoginParams(username, password));
  Future<UserProfile?> restore() => _restore(const NoParams());
  Future<void> logout() => _logout(const NoParams());
}
