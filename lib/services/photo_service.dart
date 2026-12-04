import 'dart:typed_data';

import 'api_client.dart';
import 'auth_service.dart';

/// Fotos de alumnos en Supabase Storage (bucket privado `student-photos`).
///
/// Cada foto se guarda en `{coach_id}/{student_id}-{marca}.jpg`: la primera carpeta es
/// el entrenador, y la política RLS de Storage solo le deja leer y escribir ahí. La marca
/// de tiempo cambia el nombre en cada foto nueva, así ninguna copia antigua se queda en caché.
class PhotoService {
  PhotoService(this._api, this._auth);

  static const bucket = 'student-photos';

  final ApiClient _api;
  final AuthService _auth;

  /// Descargas en curso o terminadas, por ruta. Una ruta nunca cambia de contenido.
  final _cache = <String, Future<Uint8List>>{};

  Future<Uint8List> load(String path) => _cache.putIfAbsent(path, () async {
    try {
      return await _api.downloadObject(bucket, path);
    } catch (_) {
      _cache.remove(path); // se reintentará la próxima vez
      rethrow;
    }
  });

  /// Sube la foto de un alumno y devuelve su ruta en el bucket.
  Future<String> upload(String studentId, Uint8List bytes) async {
    final coachId = _auth.session?.userId ?? '';
    final path = '$coachId/$studentId-${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _api.uploadObject(bucket, path, bytes);
    _cache[path] = Future.value(bytes);
    return path;
  }

  /// Borra una foto que ya no se usa. Si falla, solo queda un archivo huérfano.
  Future<void> remove(String path) async {
    _cache.remove(path);
    try {
      await _api.deleteObject(bucket, path);
    } catch (_) {}
  }

  void clear() => _cache.clear();
}
