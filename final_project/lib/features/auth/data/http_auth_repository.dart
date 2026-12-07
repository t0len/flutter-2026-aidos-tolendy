import '../../../core/api/api_client.dart';
import '../../../core/api/json_field.dart';
import '../../../core/storage/secure_store.dart';
import '../model/auth_user.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._client, this._store);

  static const _tokenLifetimeMinutes = 24 * 60;

  final ApiClient _client;
  final SecureStore _store;

  @override
  Future<AuthUser> login(String username, String password) async {
    final body = await _client.post('/auth/login', {
      'username': username,
      'password': password,
      'expiresInMins': _tokenLifetimeMinutes,
    }, expect: 200);
    final (token, user) = parseResponse('auth/login', () {
      final json = readObject(body, 'auth/login');
      return (readField<String>(json, 'accessToken'), AuthUser.fromJson(json));
    });
    await _store.writeToken(token);
    return user;
  }

  @override
  Future<AuthUser> me() async {
    final body = await _client.get('/auth/me');
    return parseResponse(
      'auth/me',
      () => AuthUser.fromJson(readObject(body, 'auth/me')),
    );
  }

  @override
  Future<bool> hasSession() async => await _store.readToken() != null;

  @override
  Future<void> logout() => _store.deleteToken();
}
