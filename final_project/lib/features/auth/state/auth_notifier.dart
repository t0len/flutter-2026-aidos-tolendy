import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/auth_repository.dart';
import '../model/auth_user.dart';
import 'auth_status.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository);

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.signedOut;
  AuthUser? _user;
  bool _loading = false;
  ApiException? _error;
  bool _expired = false;

  AuthStatus get status => _status;
  AuthUser? get user => _user;
  bool get loading => _loading;
  ApiException? get error => _error;

  bool get expired => _expired;

  Future<void> restore() async {
    _status = await _repository.hasSession()
        ? AuthStatus.signedIn
        : AuthStatus.signedOut;
    notifyListeners();
  }

  Future<void> loadUser() async {
    try {
      _user = await _repository.me();
      notifyListeners();
    } on UnauthorizedException {
      await sessionExpired();
    } on ApiException catch (e) {
      // The profile is optional: the app still works without the name.
      _error = e;
      notifyListeners();
    }
  }

  Future<void> login(String username, String password) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    _expired = false;
    notifyListeners();
    try {
      _user = await _repository.login(username.trim(), password);
      _status = AuthStatus.signedIn;
    } on ApiException catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repository.logout();
    _user = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }

  Future<void> sessionExpired() async {
    if (_status == AuthStatus.signedOut) return;
    _expired = true;
    await signOut();
  }
}
