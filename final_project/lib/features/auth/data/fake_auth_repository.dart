import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import '../model/auth_user.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(
    this._store, {
    this.delay = const Duration(milliseconds: 400),
  });

  static const username = 'student';
  static const password = 'student123';
  static const user = AuthUser(
    id: 1,
    username: username,
    firstName: 'Aru',
    lastName: 'Student',
    email: 'student@dormcart.app',
  );

  final SecureStore _store;
  final Duration delay;
  ApiException? failure;

  @override
  Future<AuthUser> login(String name, String pass) async {
    await Future<void>.delayed(delay);
    final error = failure;
    if (error != null) throw error;
    if (name != username || pass != password) {
      throw const RequestException(400, 'Invalid credentials');
    }
    await _store.writeToken('fake-token');
    return user;
  }

  @override
  Future<AuthUser> me() async {
    final error = failure;
    if (error != null) throw error;
    if (await _store.readToken() == null) throw const UnauthorizedException();
    return user;
  }

  @override
  Future<bool> hasSession() async => await _store.readToken() != null;

  @override
  Future<void> logout() => _store.deleteToken();
}
