import '../models/session_report.dart';

/// Límites de las fotos y vídeos de un registro, para que el espacio en Storage no crezca
/// sin control. El bucket `session-media` rechaza también cualquier archivo de más de 20 MB.
abstract final class MediaLimits {
  static const maxPhotos = 4;
  static const maxVideos = 1;

  /// Las fotos se reducen en el teléfono antes de subirlas (unos 200-400 KB).
  static const photoMaxSide = 1600.0;
  static const photoQuality = 80;
  static const maxPhotoBytes = 2 * 1024 * 1024;

  /// Duración máxima al grabar desde la app y peso máximo de cualquier vídeo.
  static const maxVideoSeconds = 30;
  static const maxVideoBytes = 20 * 1024 * 1024;

  static int maxBytes(MediaType type) => type == MediaType.video ? maxVideoBytes : maxPhotoBytes;

  static int maxCount(MediaType type) => type == MediaType.video ? maxVideos : maxPhotos;
}

enum MediaRejection { tooMany, tooBig }

/// Comprueba si se puede añadir un archivo de [type] y [bytes] a un registro que ya tiene
/// [current] archivos del mismo tipo. Devuelve `null` si se puede.
MediaRejection? checkMedia({required MediaType type, required int bytes, required int current}) {
  if (current >= MediaLimits.maxCount(type)) return MediaRejection.tooMany;
  if (bytes > MediaLimits.maxBytes(type)) return MediaRejection.tooBig;
  return null;
}

/// Megabytes con un decimal, para los mensajes: 23.4
String megabytes(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

/// Tipo MIME según la extensión del archivo elegido.
String mediaContentType(String fileName) {
  final ext = fileName.split('.').last.toLowerCase();
  return switch (ext) {
    'mov' => 'video/quicktime',
    'mp4' || 'm4v' => 'video/mp4',
    'png' => 'image/png',
    _ => 'image/jpeg',
  };
}
