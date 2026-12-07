import '../model/auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthUser> login(String username, String password);

  Future<AuthUser> me();

  Future<bool> hasSession();

  Future<void> logout();
}
