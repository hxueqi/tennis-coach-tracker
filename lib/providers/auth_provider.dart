import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Estado de la sesión del entrenador.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._auth) {
    _auth.onSessionExpired = _expire;
  }

  final AuthService _auth;
  AuthStatus _status = AuthStatus.unknown;
  bool _expired = false;

  AuthStatus get status => _status;
  String get userId => _auth.session?.userId ?? '';
  String get email => _auth.session?.email ?? '';

  /// `true` una sola vez después de que caduque la sesión, para avisar al usuario.
  bool consumeExpired() {
    final e = _expired;
    _expired = false;
    return e;
  }

  Future<void> init() async {
    final session = await _auth.restore();
    _set(session == null ? AuthStatus.unauthenticated : AuthStatus.authenticated);
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signIn(email: email, password: password);
    _set(AuthStatus.authenticated);
  }

  /// Devuelve `false` si hay que confirmar el correo antes de entrar.
  Future<bool> signUp(String fullName, String email, String password) async {
    final session = await _auth.signUp(fullName: fullName, email: email, password: password);
    if (session == null) return false;
    _set(AuthStatus.authenticated);
    return true;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _set(AuthStatus.unauthenticated);
  }

  void _expire() {
    if (_status != AuthStatus.authenticated) return;
    _expired = true;
    _set(AuthStatus.unauthenticated);
  }

  void _set(AuthStatus s) {
    _status = s;
    notifyListeners();
  }
}
