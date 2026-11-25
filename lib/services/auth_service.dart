import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'token_storage.dart';

/// Endpoints de autenticación E01–E04.
class AuthService {
  AuthService({
    required this.baseUrl,
    required this.anonKey,
    required this.storage,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _http = client ?? http.Client();

  final String baseUrl;
  final String anonKey;
  final TokenStorage storage;
  final Duration timeout;
  final http.Client _http;

  AuthSession? _session;
  Future<AuthSession>? _refreshing;

  AuthSession? get session => _session;

  /// Se llama cuando la sesión deja de ser válida y no se puede renovar.
  void Function()? onSessionExpired;

  Map<String, String> get _headers => {'apikey': anonKey, 'Content-Type': 'application/json'};

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body, {String? bearer}) async {
    final http.Response res;
    try {
      res = await _http
          .post(
            Uri.parse('$baseUrl/auth/v1/$path'),
            headers: {..._headers, if (bearer != null) 'Authorization': 'Bearer $bearer'},
            body: jsonEncode(body),
          )
          .timeout(timeout);
    } on SocketException {
      throw const ApiException(ApiErrorType.network);
    } on TimeoutException {
      throw const ApiException(ApiErrorType.network);
    } on http.ClientException {
      throw const ApiException(ApiErrorType.network);
    }
    final json = res.body.isEmpty ? null : _tryDecode(res.body);
    if (res.statusCode >= 400) throw ApiException.fromAuth(res.statusCode, json);
    return json ?? const {};
  }

  Future<AuthSession> _store(Map<String, dynamic> json) async {
    final s = AuthSession.fromAuthResponse(json);
    _session = s;
    await storage.write(s);
    return s;
  }

  /// E01. Devuelve `null` si el proyecto exige confirmar el correo antes de entrar.
  Future<AuthSession?> signUp({required String fullName, required String email, required String password}) async {
    final json = await _post('signup', {
      'email': email.trim(),
      'password': password,
      'data': {'full_name': fullName.trim()},
    });
    if (json['access_token'] is String) return _store(json);
    return null;
  }

  /// E02.
  Future<AuthSession> signIn({required String email, required String password}) async {
    final json = await _post('token?grant_type=password', {'email': email.trim(), 'password': password});
    return _store(json);
  }

  /// E03. Las llamadas simultáneas comparten una sola renovación.
  Future<AuthSession> refresh() {
    return _refreshing ??= () async {
      try {
        final current = _session ?? await storage.read();
        if (current == null) throw const ApiException(ApiErrorType.sessionExpired);
        final json = await _post('token?grant_type=refresh_token', {'refresh_token': current.refreshToken});
        return await _store(json);
      } on ApiException catch (e) {
        if (e.type != ApiErrorType.network) {
          await _clear();
          onSessionExpired?.call();
          throw const ApiException(ApiErrorType.sessionExpired);
        }
        rethrow;
      } finally {
        _refreshing = null;
      }
    }();
  }

  /// Al abrir la app: recupera y renueva la sesión guardada.
  /// Sin red se mantiene la sesión guardada para no expulsar al usuario.
  Future<AuthSession?> restore() async {
    final stored = await storage.read();
    if (stored == null) return null;
    _session = stored;
    try {
      return await refresh();
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.network) return stored;
      return null;
    }
  }

  /// Token válido para las llamadas REST, renovándolo si está a punto de caducar.
  Future<String> validAccessToken() async {
    final s = _session;
    if (s == null) throw const ApiException(ApiErrorType.sessionExpired);
    if (s.isExpiringSoon) return (await refresh()).accessToken;
    return s.accessToken;
  }

  /// E04. El token local se borra aunque falle la llamada.
  Future<void> signOut() async {
    final token = _session?.accessToken;
    try {
      if (token != null) await _post('logout', const {}, bearer: token);
    } catch (_) {
      // Sin conexión: la sesión del servidor caducará sola.
    } finally {
      await _clear();
    }
  }

  Future<void> _clear() async {
    _session = null;
    await storage.clear();
  }
}

Map<String, dynamic>? _tryDecode(String body) {
  try {
    final v = jsonDecode(body);
    return v is Map<String, dynamic> ? v : null;
  } catch (_) {
    return null;
  }
}
