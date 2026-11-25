import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trazo/models/codes.dart';
import 'package:trazo/services/api_client.dart';
import 'package:trazo/services/api_exception.dart';
import 'package:trazo/services/auth_service.dart';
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
}
