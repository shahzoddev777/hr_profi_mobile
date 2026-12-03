import '../entities/client_meta.dart';
import '../entities/user_profile.dart';

abstract class AuthRepository {
  Future<ClientMeta> meta();
  Future<UserProfile> login(String username, String password);
  Future<UserProfile?> restoreSession();
  Future<void> logout();
}
