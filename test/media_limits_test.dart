import 'package:flutter_test/flutter_test.dart';
import 'package:trazo/models/session_report.dart';
import 'package:trazo/utils/media_limits.dart';

void main() {
  const mb = 1024 * 1024;

  test('hasta 4 fotos y 1 vídeo por registro', () {
    expect(checkMedia(type: MediaType.image, bytes: 300 * 1024, current: 3), isNull);
    expect(checkMedia(type: MediaType.image, bytes: 300 * 1024, current: 4), MediaRejection.tooMany);
    expect(checkMedia(type: MediaType.video, bytes: 5 * mb, current: 0), isNull);
    expect(checkMedia(type: MediaType.video, bytes: 5 * mb, current: 1), MediaRejection.tooMany);
  });

  test('rechaza vídeos de más de 20 MB y fotos de más de 2 MB', () {
    expect(checkMedia(type: MediaType.video, bytes: 20 * mb, current: 0), isNull);
    expect(checkMedia(type: MediaType.video, bytes: 20 * mb + 1, current: 0), MediaRejection.tooBig);
    expect(checkMedia(type: MediaType.image, bytes: 2 * mb + 1, current: 0), MediaRejection.tooBig);
  });

  test('tipo MIME por extensión y megas con un decimal', () {
    expect(mediaContentType('IMG_0001.MOV'), 'video/quicktime');
    expect(mediaContentType('clip.mp4'), 'video/mp4');
    expect(mediaContentType('foto.jpg'), 'image/jpeg');
    expect(megabytes(23 * mb + mb ~/ 2), '23.5');
  });

  test('el registro lee y escribe la lista de archivos', () {
    final r = SessionReport.fromJson({
      'session_id': 's1',
      'focus_areas': ['serve'],
      'media': [
        {'path': 'u/s1/1.jpg', 'type': 'image', 'size': 1200},
        {'path': 'u/s1/2.mov', 'type': 'video', 'size': 9000},
      ],
    });
    expect(r.media.map((m) => m.type), [MediaType.image, MediaType.video]);
    expect(r.toPatchJson()['media'], [
      {'path': 'u/s1/1.jpg', 'type': 'image', 'size': 1200},
      {'path': 'u/s1/2.mov', 'type': 'video', 'size': 9000},
    ]);
    expect(SessionReport.fromJson({'session_id': 's1', 'focus_areas': ['serve']}).media, isEmpty);
  });
}
