import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trazo/models/codes.dart';
import 'package:trazo/services/api_client.dart';
import 'package:trazo/services/api_exception.dart';
import 'package:trazo/services/auth_service.dart';
import 'package:trazo/models/session_report.dart';
import 'package:trazo/services/media_service.dart';
import 'package:trazo/services/photo_service.dart';
import 'package:trazo/services/session_service.dart';
import 'package:trazo/services/student_service.dart';
import 'package:trazo/services/token_storage.dart';

const base = 'https://demo.supabase.co';

Map<String, dynamic> authBody(String access, String refresh, {int ttl = 3600}) => {
  'access_token': access,
  'refresh_token': refresh,
  'expires_in': ttl,
  'expires_at': DateTime.now().add(Duration(seconds: ttl)).millisecondsSinceEpoch ~/ 1000,
  'user': {'id': 'u1', 'email': 'coach@test.dev'},
};

http.Response json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

void main() {
  late List<http.Request> requests;
  late MemoryTokenStorage storage;

  (AuthService, ApiClient) build(Future<http.Response> Function(http.Request) handler) {
    requests = [];
    final client = MockClient((r) {
      requests.add(r);
      return handler(r);
    });
    final auth = AuthService(baseUrl: base, anonKey: 'anon', storage: storage, client: client);
    return (auth, ApiClient(baseUrl: base, anonKey: 'anon', auth: auth, client: client));
  }

  setUp(() => storage = MemoryTokenStorage());

  test('E02 guarda la sesión y E07 envía apikey, token y filtros', () async {
    final (auth, api) = build((r) async {
      if (r.url.path == '/auth/v1/token') return json(authBody('A1', 'R1'));
      return json([
        {'id': 's1', 'first_name': 'Marta', 'last_name': 'Soler'},
      ]);
    });
    await auth.signIn(email: ' coach@test.dev ', password: 'secreto123');
    expect(jsonDecode(requests.first.body)['email'], 'coach@test.dev');
    expect(storage.value!.refreshToken, 'R1');

    final list = await StudentService(api).list(StudentStatus.archived);
    final r = requests.last;
    expect(list.single.fullName, 'Marta Soler');
    expect(r.url.path, '/rest/v1/student_overview');
    expect(r.url.queryParameters['status'], 'eq.archived');
    expect(r.headers['apikey'], 'anon');
    expect(r.headers['Authorization'], 'Bearer A1');
  });

  test('E11 repite el filtro start_at para el rango', () async {
    final (auth, api) = build((r) async {
      if (r.url.path == '/auth/v1/token') return json(authBody('A1', 'R1'));
      return json(<Object>[]);
    });
    await auth.signIn(email: 'c@t.dev', password: 'x');
    await SessionService(api).inRange(DateTime.utc(2026, 11, 1), DateTime.utc(2026, 12, 1));
    final all = requests.last.url.queryParametersAll['start_at'];
    expect(all, ['gte.2026-11-01T00:00:00.000Z', 'lt.2026-12-01T00:00:00.000Z']);
  });

  test('un 401 renueva el token (E03) y repite la llamada', () async {
    var restCalls = 0;
    final (auth, api) = build((r) async {
      if (r.url.path == '/auth/v1/token') {
        return r.url.queryParameters['grant_type'] == 'password'
            ? json(authBody('OLD', 'R1'))
            : json(authBody('NEW', 'R2'));
      }
      restCalls++;
      if (r.headers['Authorization'] == 'Bearer OLD') return json({'code': 'PGRST301', 'message': 'JWT expired'}, 401);
      return json([
        {'id': 'u1', 'full_name': 'Carla'},
      ]);
    });
    await auth.signIn(email: 'c@t.dev', password: 'x');
    final rows = await api.get('coaches', query: {'id': 'eq.u1'});
    expect(rows.single['full_name'], 'Carla');
    expect(restCalls, 2);
    expect(jsonDecode(requests[2].body)['refresh_token'], 'R1');
    expect(storage.value!.accessToken, 'NEW');
  });

  test('si la renovación falla, borra la sesión y avisa', () async {
    var expired = false;
    final (auth, api) = build((r) async {
      if (r.url.queryParameters['grant_type'] == 'password') return json(authBody('OLD', 'R1'));
      if (r.url.path == '/auth/v1/token') return json({'error_code': 'refresh_token_not_found'}, 400);
      return json({'code': 'PGRST301'}, 401);
    });
    auth.onSessionExpired = () => expired = true;
    await auth.signIn(email: 'c@t.dev', password: 'x');
    await expectLater(
      api.get('students'),
      throwsA(isA<ApiException>().having((e) => e.type, 'type', ApiErrorType.sessionExpired)),
    );
    expect(expired, isTrue);
    expect(storage.value, isNull);
  });

  test('restore() renueva una sesión guardada y conserva la sesión sin red', () async {
    storage.value = AuthSession.fromAuthResponse(authBody('A0', 'R0'));
    final (auth, _) = build((r) async => json(authBody('A1', 'R1')));
    expect((await auth.restore())!.accessToken, 'A1');

    storage.value = AuthSession.fromAuthResponse(authBody('A0', 'R0'));
    final (offline, _) = build((r) async => throw http.ClientException('sin red'));
    expect((await offline.restore())!.accessToken, 'A0');
  });

  test('E16 traduce el conflicto de solapamiento', () async {
    final (auth, api) = build((r) async {
      if (r.url.path == '/auth/v1/token') return json(authBody('A1', 'R1'));
      return json({'code': '23P01', 'message': 'conflicting key value violates exclusion constraint'}, 409);
    });
    await auth.signIn(email: 'c@t.dev', password: 'x');
    await expectLater(
      api.post('sessions', {}),
      throwsA(isA<ApiException>().having((e) => e.type, 'type', ApiErrorType.overlap)),
    );
    expect(requests.last.headers['Prefer'], 'return=representation');
  });

  test('E04 borra la sesión local aunque falle la red', () async {
    final (auth, _) = build((r) async {
      if (r.url.path == '/auth/v1/token') return json(authBody('A1', 'R1'));
      throw http.ClientException('sin red');
    });
    await auth.signIn(email: 'c@t.dev', password: 'x');
    await auth.signOut();
    expect(storage.value, isNull);
    expect(auth.session, isNull);
  });

  test('fotos: sube a {coach}/{alumno}-…jpg, guarda la ruta y la descarga con sesión', () async {
    final stored = <String, List<int>>{};
    final (auth, api) = build((r) async {
      if (r.url.path == '/auth/v1/token') return json(authBody('A1', 'R1'));
      if (r.url.path.startsWith('/storage/v1/object/authenticated/')) {
        final key = r.url.path.replaceFirst('/storage/v1/object/authenticated/', '');
        return http.Response.bytes(stored[key]!, 200, headers: {'content-type': 'image/jpeg'});
      }
      if (r.url.path.startsWith('/storage/v1/object/')) {
        stored[r.url.path.replaceFirst('/storage/v1/object/', '')] = r.bodyBytes;
        return json({'Key': 'ok'});
      }
      return json([
        {'id': 'st1', 'first_name': 'Marta', 'last_name': 'Soler', 'photo_path': jsonDecode(r.body)['photo_path']},
      ]);
    });
    await auth.signIn(email: 'c@t.dev', password: 'x');
    final photos = PhotoService(api, auth);

    final path = await photos.upload('st1', Uint8List.fromList([1, 2, 3]));
    final upload = requests.last;
    expect(path, startsWith('u1/st1-'));
    expect(path, endsWith('.jpg'));
    expect(upload.method, 'POST');
    expect(upload.url.path, '/storage/v1/object/student-photos/$path');
    expect(upload.headers['Content-Type'], 'image/jpeg');
    expect(upload.headers['x-upsert'], 'true');
    expect(upload.headers['Authorization'], 'Bearer A1');

    final student = await StudentService(api).setPhoto('st1', path);
    expect(jsonDecode(requests.last.body), {'photo_path': path});
    expect(student.photoPath, path);

    photos.clear();
    expect(await photos.load(path), [1, 2, 3]);
    expect(requests.last.url.path, '/storage/v1/object/authenticated/student-photos/$path');
  });

  test('Storage también renueva el token ante un 401', () async {
    var storageCalls = 0;
    final (auth, api) = build((r) async {
      if (r.url.path == '/auth/v1/token') {
        return json(r.url.queryParameters['grant_type'] == 'refresh_token' ? authBody('A2', 'R2') : authBody('A1', 'R1'));
      }
      storageCalls++;
      if (r.headers['Authorization'] == 'Bearer A1') return json({'message': 'jwt expired'}, 401);
      return http.Response.bytes([9], 200);
    });
    await auth.signIn(email: 'c@t.dev', password: 'x');
    final bytes = await api.downloadObject('student-photos', 'u1/x.jpg');
    expect(bytes, [9]);
    expect(storageCalls, 2);
    expect(requests.last.headers['Authorization'], 'Bearer A2');
  });

  test('media: sube a {coach}/{sesión}/…mp4 con su tipo, firma la URL del vídeo y la guarda en el registro', () async {
    final (auth, api) = build((r) async {
      if (r.url.path == '/auth/v1/token') return json(authBody('A1', 'R1'));
      if (r.url.path.startsWith('/storage/v1/object/sign/')) {
        return json({'signedURL': '/object/sign/session-media/u1/s9/1.mp4?token=T'});
      }
      if (r.url.path.startsWith('/storage/')) return json({'Key': 'ok'});
      return json([
        {'id': 'r1', 'session_id': 's9', 'focus_areas': ['serve']},
      ]);
    });
    await auth.signIn(email: 'c@t.dev', password: 'x');
    final media = MediaService(api, auth);

    final item = await media.upload('s9', Uint8List(10), type: MediaType.video, contentType: 'video/mp4');
    final up = requests.last;
    expect(up.method, 'POST');
    expect(up.url.path, matches(RegExp(r'^/storage/v1/object/session-media/u1/s9/\d+\.mp4$')));
    expect(up.headers['Content-Type'], 'video/mp4');
    expect(item.size, 10);
    expect(item.isVideo, isTrue);

    final url = await media.videoUrl(item.path);
    expect(jsonDecode(requests.last.body), {'expiresIn': 3600});
    expect(url.toString(), '$base/storage/v1/object/sign/session-media/u1/s9/1.mp4?token=T');

    await SessionService(api).complete(SessionReport(sessionId: 's9', focusAreas: const ['serve'], media: [item]));
    final rpc = jsonDecode(requests.last.body) as Map<String, dynamic>;
    expect(requests.last.url.path, '/rest/v1/rpc/complete_session');
    expect(rpc['media'], [
      {'path': item.path, 'type': 'video', 'size': 10},
    ]);
  });
}
