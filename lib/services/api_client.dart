import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'auth_service.dart';

/// Parámetros de consulta de PostgREST. Un valor `List<String>` repite la clave
/// (p. ej. `start_at=gte.X&start_at=lt.Y`).
typedef Query = Map<String, Object>;

/// Cliente de la API REST de Supabase (`/rest/v1`) y de Storage (`/storage/v1`).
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

  /// Envía una petición con el token vigente. Ante un 401 renueva el token una vez y la repite.
  Future<http.Response> _request(
    String method,
    Uri uri, {
    Map<String, String> headers = const {},
    List<int>? bodyBytes,
    Duration? timeout,
    bool retried = false,
  }) async {
    final token = await auth.validAccessToken();
    final request = http.Request(method, uri)
      ..headers.addAll({'apikey': anonKey, 'Authorization': 'Bearer $token', ...headers});
    if (bodyBytes != null) request.bodyBytes = bodyBytes;

    final http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(request).timeout(timeout ?? this.timeout));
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
      return _request(method, uri, headers: headers, bodyBytes: bodyBytes, timeout: timeout, retried: true);
    }
    if (res.statusCode == 401) throw const ApiException(ApiErrorType.sessionExpired);
    return res;
  }

  Future<dynamic> _send(String method, String path, {Query? query, Object? body}) async {
    final res = await _request(
      method,
      _uri(path, query),
      headers: {
        'Accept': 'application/json',
        if (body != null) 'Content-Type': 'application/json',
        if (method == 'POST' || method == 'PATCH') 'Prefer': 'return=representation',
      },
      bodyBytes: body == null ? null : utf8.encode(jsonEncode(body)),
    );
    final decoded = res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 400) {
      throw ApiException.fromRest(res.statusCode, decoded is Map<String, dynamic> ? decoded : null);
    }
    return decoded;
  }

  // ---------------------------------------------------------------- Storage

  Uri _object(String bucket, String path, {bool authenticated = false}) =>
      Uri.parse('$baseUrl/storage/v1/object/${authenticated ? 'authenticated/' : ''}$bucket/$path');

  static void _checkStorage(http.Response res) {
    if (res.statusCode < 400) return;
    final type = res.statusCode == 404 || res.statusCode == 400 ? ApiErrorType.notFound : ApiErrorType.server;
    throw ApiException(type, statusCode: res.statusCode, detail: res.body);
  }

  /// Sube (o sustituye) un archivo en un bucket de Storage. Los archivos grandes (vídeos)
  /// tienen más tiempo: unos 2 segundos por MB, con un mínimo del tiempo normal.
  Future<void> uploadObject(String bucket, String path, Uint8List bytes, {String contentType = 'image/jpeg'}) async {
    final perMb = Duration(seconds: 2 * (bytes.length ~/ (1024 * 1024)));
    final res = await _request(
      'POST',
      _object(bucket, path),
      headers: {'Content-Type': contentType, 'x-upsert': 'true'},
      bodyBytes: bytes,
      timeout: perMb > timeout ? perMb : null,
    );
    _checkStorage(res);
  }

  /// Dirección firmada y temporal de un archivo privado (para reproducir vídeos).
  Future<Uri> signedObjectUrl(String bucket, String path, {int expiresIn = 3600}) async {
    final res = await _request(
      'POST',
      Uri.parse('$baseUrl/storage/v1/object/sign/$bucket/$path'),
      headers: {'Content-Type': 'application/json'},
      bodyBytes: utf8.encode(jsonEncode({'expiresIn': expiresIn})),
    );
    _checkStorage(res);
    final signed = (jsonDecode(res.body) as Map)['signedURL'] as String;
    return Uri.parse('$baseUrl/storage/v1$signed');
  }

  /// Descarga un archivo de un bucket privado con la sesión del usuario.
  Future<Uint8List> downloadObject(String bucket, String path) async {
    final res = await _request('GET', _object(bucket, path, authenticated: true));
    _checkStorage(res);
    return res.bodyBytes;
  }

  Future<void> deleteObject(String bucket, String path) async {
    final res = await _request('DELETE', _object(bucket, path));
    _checkStorage(res);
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
