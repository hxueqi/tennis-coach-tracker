import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'auth_service.dart';

/// Parámetros de consulta de PostgREST. Un valor `List<String>` repite la clave
/// (p. ej. `start_at=gte.X&start_at=lt.Y`).
typedef Query = Map<String, Object>;

/// Cliente de la API REST de Supabase (`/rest/v1`).
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.anonKey,
    required this.auth,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _http = client ?? http.Client();

  final String baseUrl;
  final String anonKey;
  final AuthService auth;
  final Duration timeout;
  final http.Client _http;

  Uri _uri(String path, Query? query) {
    final uri = Uri.parse('$baseUrl/rest/v1/$path');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: {
        for (final e in query.entries)
          e.key: e.value is List ? (e.value as List).map((v) => '$v').toList() : '${e.value}',
      },
    );
  }

  Future<dynamic> _send(String method, String path, {Query? query, Object? body, bool retried = false}) async {
    final token = await auth.validAccessToken();
    final request = http.Request(method, _uri(path, query))
      ..headers.addAll({
        'apikey': anonKey,
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        if (body != null) 'Content-Type': 'application/json',
        if (method == 'POST' || method == 'PATCH') 'Prefer': 'return=representation',
      });
    if (body != null) request.body = jsonEncode(body);

    final http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(request).timeout(timeout));
    } on SocketException {
      throw const ApiException(ApiErrorType.network);
    } on TimeoutException {
      throw const ApiException(ApiErrorType.network);
    } on http.ClientException {
      throw const ApiException(ApiErrorType.network);
    }

    // Token caducado o revocado: se renueva una vez y se repite la llamada.
    if (res.statusCode == 401 && !retried) {
      await auth.refresh();
      return _send(method, path, query: query, body: body, retried: true);
    }
    final decoded = res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 400) {
      if (res.statusCode == 401) throw const ApiException(ApiErrorType.sessionExpired);
      throw ApiException.fromRest(res.statusCode, decoded is Map<String, dynamic> ? decoded : null);
    }
    return decoded;
  }

  Future<List<Map<String, dynamic>>> get(String path, {Query? query}) async =>
      _rows(await _send('GET', path, query: query));

  Future<List<Map<String, dynamic>>> post(String path, Object body) async =>
      _rows(await _send('POST', path, body: body));

  Future<List<Map<String, dynamic>>> patch(String path, {required Query query, required Object body}) async =>
      _rows(await _send('PATCH', path, query: query, body: body));

  /// Llama a una función SQL expuesta como `/rest/v1/rpc/{name}`.
  Future<dynamic> rpc(String name, Map<String, dynamic> params) => _send('POST', 'rpc/$name', body: params);

  /// Primera fila o error 404.
  static Map<String, dynamic> single(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) throw const ApiException(ApiErrorType.notFound, statusCode: 404);
    return rows.first;
  }
}

List<Map<String, dynamic>> _rows(dynamic decoded) {
  if (decoded is List) return decoded.cast<Map<String, dynamic>>();
  if (decoded is Map<String, dynamic>) return [decoded];
  return const [];
}
