import 'dart:typed_data';

import '../models/session_report.dart';
import 'api_client.dart';
import 'auth_service.dart';

/// Fotos y vídeos de los registros en Supabase Storage (bucket privado `session-media`).
///
/// Cada archivo se guarda en `{coach_id}/{session_id}/{marca}.{ext}`. Como en las fotos
/// de alumnos, la política RLS solo deja al entrenador usar su propia carpeta.
class MediaService {
  MediaService(this._api, this._auth);

  static const bucket = 'session-media';

  final ApiClient _api;
  final AuthService _auth;

  /// Miniaturas de fotos ya descargadas, por ruta. Una ruta nunca cambia de contenido.
  final _cache = <String, Future<Uint8List>>{};

  /// E23: sube un archivo y devuelve el elemento para guardarlo en el registro.
  Future<MediaItem> upload(String sessionId, Uint8List bytes, {required MediaType type, required String contentType}) async {
    final coachId = _auth.session?.userId ?? '';
    final ext = switch (contentType) {
      'video/quicktime' => 'mov',
      'video/mp4' => 'mp4',
      'image/png' => 'png',
      _ => 'jpg',
    };
    final path = '$coachId/$sessionId/${DateTime.now().microsecondsSinceEpoch}.$ext';
    await _api.uploadObject(bucket, path, bytes, contentType: contentType);
    if (type == MediaType.image) _cache[path] = Future.value(bytes);
    return MediaItem(path: path, type: type, size: bytes.length);
  }

  /// E24: descarga una foto con la sesión del entrenador.
  Future<Uint8List> load(String path) => _cache.putIfAbsent(path, () async {
    try {
      return await _api.downloadObject(bucket, path);
    } catch (_) {
      _cache.remove(path);
      rethrow;
    }
  });

  /// E25: dirección temporal (1 hora) para reproducir un vídeo sin descargarlo entero.
  Future<Uri> videoUrl(String path) => _api.signedObjectUrl(bucket, path, expiresIn: 3600);

  /// E22: borra archivos que ya no se usan. Si falla, solo quedan archivos huérfanos.
  Future<void> removeAll(Iterable<String> paths) async {
    for (final path in paths) {
      _cache.remove(path);
      try {
        await _api.deleteObject(bucket, path);
      } catch (_) {}
    }
  }

  void clear() => _cache.clear();
}
