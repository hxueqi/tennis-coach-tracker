// Servidor local que imita las partes de Supabase que usa Trazo
// (Auth `/auth/v1` y PostgREST `/rest/v1`), para desarrollar y probar sin conexión.
//
//   dart run tool/mock_supabase.dart            # vacío
//   dart run tool/mock_supabase.dart --seed     # con entrenador y alumnos de ejemplo
//   dart run tool/mock_supabase.dart --seed --token-ttl=60   # token de 60 s para probar la renovación
//
// Usuario de ejemplo (--seed): demo@trazo.app / trazo1234
//
// Reproduce las reglas del esquema real (supabase/schema.sql): cada entrenador solo ve
// sus datos, no se solapan sesiones previstas y `complete_session` es atómica.
// Los datos viven en memoria y se pierden al cerrar el servidor.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data' show BytesBuilder;

const demoEmail = 'demo@trazo.app';
const demoPassword = 'trazo1234';

final _rand = Random.secure();
String _id() {
  String h(int n) => List.generate(n, (_) => _rand.nextInt(16).toRadixString(16)).join();
  return '${h(8)}-${h(4)}-4${h(3)}-a${h(3)}-${h(12)}';
}

String _token() => base64Url.encode(List.generate(32, (_) => _rand.nextInt(256))).replaceAll('=', '');

class _Db {
  final users = <String, Map<String, dynamic>>{}; // email → usuario
  final access = <String, (String, DateTime)>{}; // token → (uid, caducidad)
  final refresh = <String, String>{}; // refresh → uid
  final coaches = <Map<String, dynamic>>[];
  final students = <Map<String, dynamic>>[];
  final sessions = <Map<String, dynamic>>[];
  final reports = <Map<String, dynamic>>[];
  final files = <String, (List<int>, String)>{}; // bucket/ruta → (bytes, tipo)
  final signed = <String, String>{}; // token de dirección firmada → bucket/ruta
  Duration ttl = const Duration(hours: 1);

  List<Map<String, dynamic>> table(String name) => switch (name) {
    'coaches' => coaches,
    'students' => students,
    'sessions' => sessions,
    'session_reports' => reports,
    _ => throw _HttpError(404, {'code': '42P01', 'message': 'relation "$name" does not exist'}),
  };

  Map<String, dynamic> issue(String uid) {
    final at = _token();
    final rt = _token();
    final exp = DateTime.now().add(ttl);
    access[at] = (uid, exp);
    refresh[rt] = uid;
    final user = users.values.firstWhere((u) => u['id'] == uid);
    return {
      'access_token': at,
      'token_type': 'bearer',
      'expires_in': ttl.inSeconds,
      'expires_at': exp.millisecondsSinceEpoch ~/ 1000,
      'refresh_token': rt,
      'user': {
        'id': uid,
        'email': user['email'],
        'user_metadata': {'full_name': user['full_name']},
      },
    };
  }

  String createUser(String email, String password, String fullName) {
    final id = _id();
    users[email] = {'id': id, 'email': email, 'password': password, 'full_name': fullName};
    // Equivale al trigger handle_new_user.
    coaches.add({'id': id, 'full_name': fullName, 'phone': null, 'club': null, 'created_at': _now()});
    return id;
  }
}

class _HttpError implements Exception {
  _HttpError(this.status, this.body);
  final int status;
  final Map<String, dynamic> body;
}

String _now() => DateTime.now().toUtc().toIso8601String();

Future<void> main(List<String> args) async {
  final db = _Db();
  final ttlArg = args.where((a) => a.startsWith('--token-ttl=')).firstOrNull;
  if (ttlArg != null) db.ttl = Duration(seconds: int.parse(ttlArg.split('=').last));
  if (args.contains('--seed')) _seed(db);
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 54321;

  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln(
    'Trazo · servidor local en http://127.0.0.1:$port '
    '(token ${db.ttl.inSeconds} s${args.contains('--seed') ? ', usuario $demoEmail / $demoPassword' : ''})',
  );

  await for (final req in server) {
    final started = DateTime.now();
    var status = 200;
    // CORS: permite usar la app desde el navegador (flutter run -d chrome / web-server).
    req.response.headers
      ..set('Access-Control-Allow-Origin', '*')
      ..set('Access-Control-Allow-Methods', 'GET, POST, PATCH, DELETE, OPTIONS')
      ..set('Access-Control-Allow-Headers', 'apikey, authorization, content-type, accept, prefer, x-upsert');
    if (req.method == 'OPTIONS') {
      req.response.statusCode = 204;
      await req.response.close();
      continue;
    }
    try {
      final bytes = await req.fold<BytesBuilder>(BytesBuilder(), (b, d) => b..add(d)).then((b) => b.takeBytes());
      if (req.uri.pathSegments.isNotEmpty && req.uri.pathSegments.first == 'storage') {
        status = _storage(db, req, bytes);
      } else {
        final body = utf8.decode(bytes);
        final json = body.isEmpty ? null : jsonDecode(body);
        final (code, result) = _route(db, req, json);
        status = code;
        req.response.statusCode = code;
        req.response.headers.contentType = ContentType.json;
        if (result != null) req.response.write(jsonEncode(result));
      }
    } on _HttpError catch (e) {
      status = e.status;
      req.response
        ..statusCode = e.status
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(e.body));
    } catch (e, st) {
      status = 500;
      stderr.writeln('$e\n$st');
      req.response
        ..statusCode = 500
        ..write(jsonEncode({'message': '$e'}));
    }
    await req.response.close();
    final ms = DateTime.now().difference(started).inMilliseconds;
    stdout.writeln('${req.method.padRight(5)} $status ${Uri.decodeComponent(req.uri.toString())} (${ms}ms)');
  }
}

(int, Object?) _route(_Db db, HttpRequest req, Object? body) {
  if (req.headers.value('apikey') == null) {
    throw _HttpError(401, {'message': 'No API key found in request'});
  }
  final segs = req.uri.pathSegments;
  if (segs.length >= 3 && segs[0] == 'auth' && segs[1] == 'v1') return _auth(db, req, segs[2], body);
  if (segs.length >= 3 && segs[0] == 'rest' && segs[1] == 'v1') {
    final uid = _uid(db, req);
    if (segs[2] == 'rpc') return _rpc(db, uid, segs[3], body as Map<String, dynamic>);
    return _rest(db, uid, req, segs[2], body);
  }
  throw _HttpError(404, {'message': 'Not found'});
}

String _uid(_Db db, HttpRequest req) {
  final auth = req.headers.value('authorization') ?? '';
  final token = auth.startsWith('Bearer ') ? auth.substring(7) : '';
  final entry = db.access[token];
  if (entry == null || entry.$2.isBefore(DateTime.now())) {
    throw _HttpError(401, {'code': 'PGRST301', 'message': 'JWT expired'});
  }
  return entry.$1;
}

// ------------------------------------------------------------------ Storage

/// Tamaño máximo por archivo de cada bucket, igual que en `supabase/schema.sql`.
const _bucketLimits = {'student-photos': 2 * 1024 * 1024, 'session-media': 20 * 1024 * 1024};

/// Imita Supabase Storage para las fotos y los vídeos: subir, descargar con sesión, firmar y borrar.
/// Como la política RLS real, solo deja usar la carpeta que empieza por el id del usuario.
int _storage(_Db db, HttpRequest req, List<int> bytes) {
  final segs = req.uri.pathSegments; // storage, v1, object, [authenticated | sign,] bucket, ...ruta
  if (segs.length < 5 || segs[1] != 'v1' || segs[2] != 'object') throw _HttpError(404, {'message': 'Not found'});
  final res = req.response;

  // GET de una dirección firmada: no lleva cabeceras, el token de la URL basta.
  if (segs[3] == 'sign' && req.method == 'GET') {
    final key = segs.sublist(4).join('/');
    final file = db.files[key];
    if (file == null || db.signed[req.uri.queryParameters['token']] != key) {
      throw _HttpError(400, {'statusCode': '400', 'error': 'InvalidSignature', 'message': 'Invalid signature'});
    }
    return _sendFile(req, file);
  }

  if (req.headers.value('apikey') == null) throw _HttpError(401, {'message': 'No API key found in request'});
  final uid = _uid(db, req);
  final signing = segs[3] == 'sign';
  final rest = segs.sublist(segs[3] == 'authenticated' || signing ? 4 : 3);
  final bucket = rest.first;
  final path = rest.sublist(1).join('/');
  if (rest.length < 3 || rest[1] != uid) {
    throw _HttpError(403, {
      'statusCode': '403',
      'error': 'Unauthorized',
      'message': 'new row violates row-level security policy',
    });
  }
  final key = '$bucket/$path';
  if (signing) {
    if (!db.files.containsKey(key)) {
      throw _HttpError(400, {'statusCode': '404', 'error': 'not_found', 'message': 'Object not found'});
    }
    final token = _id();
    db.signed[token] = key;
    res.headers.contentType = ContentType.json;
    res.write(jsonEncode({'signedURL': '/object/sign/$key?token=$token'}));
    return 200;
  }
  switch (req.method) {
    case 'POST' || 'PUT':
      final limit = _bucketLimits[bucket];
      if (limit != null && bytes.length > limit) {
        throw _HttpError(413, {'statusCode': '413', 'error': 'Payload too large', 'message': 'The object exceeded the maximum allowed size'});
      }
      db.files[key] = (bytes, req.headers.contentType?.mimeType ?? 'application/octet-stream');
      res.headers.contentType = ContentType.json;
      res.write(jsonEncode({'Key': key}));
      return 200;
    case 'GET':
      final file = db.files[key];
      if (file == null) {
        throw _HttpError(400, {'statusCode': '404', 'error': 'not_found', 'message': 'Object not found'});
      }
      return _sendFile(req, file);
    case 'DELETE':
      db.files.remove(key);
      res.headers.contentType = ContentType.json;
      res.write('[]');
      return 200;
  }
  throw _HttpError(405, {'message': 'Method not allowed'});
}

/// Envía un archivo respetando la cabecera Range, como Storage.
/// El reproductor de vídeo de iOS no reproduce nada sin respuestas 206.
int _sendFile(HttpRequest req, (List<int>, String) file) {
  final res = req.response;
  final data = file.$1;
  res.headers
    ..contentType = ContentType.parse(file.$2)
    ..set('Accept-Ranges', 'bytes');
  final range = RegExp(r'^bytes=(\d*)-(\d*)$').firstMatch(req.headers.value('range') ?? '');
  if (range == null || data.isEmpty) {
    res.add(data);
    return 200;
  }
  var start = int.tryParse(range[1]!);
  var end = int.tryParse(range[2]!);
  if (start == null) {
    start = data.length - (end ?? data.length);
    end = data.length - 1;
  }
  end = (end == null || end >= data.length) ? data.length - 1 : end;
  if (start < 0 || start > end) {
    res.statusCode = 416;
    res.headers.set('Content-Range', 'bytes */${data.length}');
    return 416;
  }
  res.statusCode = 206;
  res.headers.set('Content-Range', 'bytes $start-$end/${data.length}');
  res.add(data.sublist(start, end + 1));
  return 206;
}

// ------------------------------------------------------------------ Auth

(int, Object?) _auth(_Db db, HttpRequest req, String action, Object? body) {
  final b = (body as Map?)?.cast<String, dynamic>() ?? const {};
  switch (action) {
    case 'signup':
      final email = (b['email'] as String? ?? '').trim().toLowerCase();
      final password = b['password'] as String? ?? '';
      if (db.users.containsKey(email)) {
        throw _HttpError(422, {'code': 422, 'error_code': 'user_already_exists', 'msg': 'User already registered'});
      }
      if (password.length < 6) {
        throw _HttpError(422, {
          'code': 422,
          'error_code': 'weak_password',
          'msg': 'Password should be at least 6 characters.',
        });
      }
      final meta = (b['data'] as Map?) ?? const {};
      final uid = db.createUser(email, password, (meta['full_name'] as String?) ?? '');
      return (200, db.issue(uid));
    case 'token':
      final grant = req.uri.queryParameters['grant_type'];
      if (grant == 'password') {
        final user = db.users[(b['email'] as String? ?? '').trim().toLowerCase()];
        if (user == null || user['password'] != b['password']) {
          throw _HttpError(400, {'code': 400, 'error_code': 'invalid_credentials', 'msg': 'Invalid login credentials'});
        }
        return (200, db.issue(user['id'] as String));
      }
      if (grant == 'refresh_token') {
        final uid = db.refresh.remove(b['refresh_token']);
        if (uid == null) {
          throw _HttpError(400, {
            'code': 400,
            'error_code': 'refresh_token_not_found',
            'msg': 'Invalid Refresh Token: Refresh Token Not Found',
          });
        }
        return (200, db.issue(uid));
      }
      throw _HttpError(400, {'error_code': 'validation_failed', 'msg': 'Unsupported grant_type'});
    case 'logout':
      final token = (req.headers.value('authorization') ?? '').replaceFirst('Bearer ', '');
      final uid = db.access.remove(token)?.$1;
      if (uid != null) db.refresh.removeWhere((_, v) => v == uid);
      return (204, null);
  }
  throw _HttpError(404, {'msg': 'Not found'});
}

// ------------------------------------------------------------------ PostgREST

Comparable? _cmpValue(Object? v) {
  if (v == null) return null;
  if (v is num) return v;
  final s = v.toString();
  if (s.length >= 10 && s[4] == '-' && s[7] == '-') {
    final d = DateTime.tryParse(s);
    if (d != null) return d.toUtc().millisecondsSinceEpoch;
  }
  return s;
}

bool _match(Map<String, dynamic> row, String column, String filter) {
  final dot = filter.indexOf('.');
  final op = filter.substring(0, dot);
  final raw = filter.substring(dot + 1);
  final a = _cmpValue(row[column]);
  final b = _cmpValue(raw);
  if (op == 'is') return raw == 'null' ? row[column] == null : row[column] != null;
  if (a == null || b == null) return op == 'neq';
  final c = a.runtimeType == b.runtimeType ? a.compareTo(b) : a.toString().compareTo(b.toString());
  return switch (op) {
    'eq' => c == 0,
    'neq' => c != 0,
    'gt' => c > 0,
    'gte' => c >= 0,
    'lt' => c < 0,
    'lte' => c <= 0,
    _ => throw _HttpError(400, {'code': 'PGRST100', 'message': 'unsupported operator $op'}),
  };
}

const _reserved = {'select', 'order', 'limit', 'offset'};

List<Map<String, dynamic>> _filter(List<Map<String, dynamic>> rows, Map<String, List<String>> q) {
  return rows.where((r) {
    for (final e in q.entries) {
      if (_reserved.contains(e.key)) continue;
      for (final f in e.value) {
        if (!_match(r, e.key, f)) return false;
      }
    }
    return true;
  }).toList();
}

List<Map<String, dynamic>> _view(_Db db, String uid, String name) {
  if (name == 'student_overview') {
    final now = DateTime.now().toUtc();
    return db.students.where((s) => s['coach_id'] == uid).map((s) {
      final mine = db.sessions.where((x) => x['student_id'] == s['id']);
      final done = mine.where((x) => x['status'] == 'completed').map((x) => DateTime.parse(x['start_at'] as String));
      final next = mine
          .where((x) => x['status'] == 'scheduled')
          .map((x) => DateTime.parse(x['start_at'] as String))
          .where((d) => !d.isBefore(now));
      return {
        ...s,
        'last_session_at': done.isEmpty ? null : done.reduce((a, b) => a.isAfter(b) ? a : b).toIso8601String(),
        'next_session_at': next.isEmpty ? null : next.reduce((a, b) => a.isBefore(b) ? a : b).toIso8601String(),
      };
    }).toList();
  }
  final t = db.table(name);
  return name == 'coaches' ? t.where((c) => c['id'] == uid).toList() : t.where((r) => r['coach_id'] == uid).toList();
}

Map<String, dynamic> _embed(_Db db, Map<String, dynamic> row, String select) {
  final out = <String, dynamic>{};
  final top = <String>[];
  var depth = 0, start = 0;
  for (var i = 0; i <= select.length; i++) {
    if (i == select.length || (select[i] == ',' && depth == 0)) {
      top.add(select.substring(start, i));
      start = i + 1;
    } else if (select[i] == '(') {
      depth++;
    } else if (select[i] == ')') {
      depth--;
    }
  }
  for (final part in top) {
    final paren = part.indexOf('(');
    if (paren < 0) {
      if (part == '*') {
        out.addAll(row);
      } else {
        out[part] = row[part];
      }
      continue;
    }
    final rel = part.substring(0, paren);
    final cols = part.substring(paren + 1, part.length - 1).split(',');
    Map<String, dynamic>? pick(Map<String, dynamic>? r) =>
        r == null ? null : (cols.contains('*') ? Map.of(r) : {for (final c in cols) c: r[c]});
    if (rel == 'students') {
      out['students'] = pick(db.students.where((s) => s['id'] == row['student_id']).firstOrNull);
    } else if (rel == 'session_reports') {
      out['session_reports'] = pick(db.reports.where((r) => r['session_id'] == row['id']).firstOrNull);
    }
  }
  return out;
}

void _checkOverlap(_Db db, Map<String, dynamic> s) {
  if (s['status'] != 'scheduled') return;
  final a = DateTime.parse(s['start_at'] as String);
  final b = DateTime.parse(s['end_at'] as String);
  if (!b.isAfter(a)) throw _HttpError(400, {'code': '23514', 'message': 'new row violates check constraint'});
  final clash = db.sessions.any(
    (o) =>
        o['id'] != s['id'] &&
        o['coach_id'] == s['coach_id'] &&
        o['status'] == 'scheduled' &&
        DateTime.parse(o['start_at'] as String).isBefore(b) &&
        DateTime.parse(o['end_at'] as String).isAfter(a),
  );
  if (clash) {
    throw _HttpError(409, {
      'code': '23P01',
      'message': 'conflicting key value violates exclusion constraint "sessions_no_overlap"',
    });
  }
}

const _writable = {
  'coaches': {'full_name', 'phone', 'club'},
  'students': {
    'first_name',
    'last_name',
    'phone',
    'email',
    'birth_date',
    'level',
    'dominant_hand',
    'backhand_type',
    'goals',
    'status',
  },
  'sessions': {'student_id', 'start_at', 'end_at', 'location', 'planned_goal', 'status'},
  'session_reports': {'focus_areas', 'drills', 'ratings', 'effort', 'notes', 'next_goals', 'media'},
};

void _validate(_Db db, String uid, String table, Map<String, dynamic> row) {
  if (table == 'students') {
    for (final f in ['first_name', 'last_name']) {
      if ((row[f] as String? ?? '').trim().isEmpty) {
        throw _HttpError(400, {'code': '23514', 'message': 'violates check constraint on $f'});
      }
    }
  }
  if (table == 'sessions') {
    final ok = db.students.any((s) => s['id'] == row['student_id'] && s['coach_id'] == uid);
    if (!ok) throw _HttpError(403, {'code': '42501', 'message': 'new row violates row-level security policy'});
    _checkOverlap(db, row);
  }
  if (table == 'session_reports' && ((row['focus_areas'] as List?) ?? const []).isEmpty) {
    throw _HttpError(400, {'code': '23514', 'message': 'violates check constraint on focus_areas'});
  }
  if (table == 'session_reports' && ((row['media'] as List?) ?? const []).length > 5) {
    throw _HttpError(400, {'code': '23514', 'message': 'violates check constraint session_reports_media_check'});
  }
}

(int, Object?) _rest(_Db db, String uid, HttpRequest req, String table, Object? body) {
  final q = req.uri.queryParametersAll;
  switch (req.method) {
    case 'GET':
      var rows = _filter(_view(db, uid, table), q);
      final order = q['order']?.first;
      if (order != null) {
        final keys = order.split(',').map((o) => o.split('.')).toList();
        rows.sort((x, y) {
          for (final k in keys) {
            final a = _cmpValue(x[k[0]]), b = _cmpValue(y[k[0]]);
            final c = a == null ? (b == null ? 0 : 1) : (b == null ? -1 : a.compareTo(b));
            if (c != 0) return k.length > 1 && k[1] == 'desc' ? -c : c;
          }
          return 0;
        });
      }
      final offset = int.tryParse(q['offset']?.first ?? '') ?? 0;
      final limit = int.tryParse(q['limit']?.first ?? '');
      rows = rows.skip(offset).take(limit ?? rows.length).toList();
      final select = q['select']?.first ?? '*';
      return (200, rows.map((r) => _embed(db, r, select)).toList());

    case 'POST':
      if (table == 'coaches' || table == 'session_reports') {
        throw _HttpError(403, {'code': '42501', 'message': 'permission denied'});
      }
      final input = (body as Map).cast<String, dynamic>();
      final row = <String, dynamic>{
        'id': _id(),
        'coach_id': uid,
        'created_at': _now(),
        if (table == 'students') ...{
          'level': 'intermediate',
          'dominant_hand': 'right',
          'backhand_type': 'two_handed',
          'status': 'active',
        },
        if (table == 'sessions') 'status': 'scheduled',
        for (final e in input.entries)
          if (_writable[table]!.contains(e.key)) e.key: e.value,
      };
      _validate(db, uid, table, row);
      db.table(table).add(row);
      return (201, [row]);

    case 'PATCH':
      final input = (body as Map).cast<String, dynamic>();
      final targets = _filter(_view(db, uid, table), q).map((r) => r['id']).toSet();
      final updated = <Map<String, dynamic>>[];
      for (final row in db.table(table).where((r) => targets.contains(r['id']))) {
        final next = {
          ...row,
          for (final e in input.entries)
            if (_writable[table]!.contains(e.key)) e.key: e.value,
          if (table == 'session_reports') 'updated_at': _now(),
        };
        _validate(db, uid, table, next);
        updated.add(next);
      }
      for (final n in updated) {
        final t = db.table(table);
        t[t.indexWhere((r) => r['id'] == n['id'])] = n;
      }
      return (200, updated);
  }
  throw _HttpError(405, {'message': 'Method not allowed'});
}

(int, Object?) _rpc(_Db db, String uid, String name, Map<String, dynamic> p) {
  if (name != 'complete_session') throw _HttpError(404, {'code': 'PGRST202', 'message': 'function not found'});
  final s = db.sessions.where((x) => x['id'] == p['session_id'] && x['coach_id'] == uid).firstOrNull;
  final started = s != null && !DateTime.parse(s['start_at'] as String).isAfter(DateTime.now());
  if (s == null || s['status'] != 'scheduled' || !started) {
    throw _HttpError(400, {'code': 'P0001', 'message': 'session_not_available'});
  }
  final report = {
    'id': _id(),
    'session_id': s['id'],
    'coach_id': uid,
    'focus_areas': p['focus_areas'],
    'drills': p['drills'],
    'ratings': p['ratings'] ?? {},
    'effort': p['effort'],
    'notes': p['notes'],
    'next_goals': p['next_goals'],
    'media': p['media'] ?? [],
    'created_at': _now(),
    'updated_at': _now(),
  };
  _validate(db, uid, 'session_reports', report);
  s['status'] = 'completed';
  db.reports.add(report);
  return (200, report);
}

// ------------------------------------------------------------------ Datos de ejemplo

void _seed(_Db db) {
  final uid = db.createUser(demoEmail, demoPassword, 'Carla Gil');
  db.coaches.first['club'] = 'Club Tennis Montjuïc';
  final people = [
    ('Marta', 'Soler', 'intermediate', 'right', 'two_handed', 'Ganar profundidad con el revés cruzado.'),
    ('Pau', 'Ferrer', 'advanced', 'right', 'one_handed', 'Primer saque más consistente para torneos.'),
    ('Laia', 'Vidal', 'competition', 'left', 'two_handed', 'Mejorar el juego en la red.'),
    ('Joan', 'Riba', 'beginner', 'right', 'two_handed', null),
    ('Núria', 'Costa', 'intermediate', 'left', 'one_handed', 'Consistencia desde el fondo.'),
  ];
  final ids = <String>[];
  for (final p in people) {
    final id = _id();
    ids.add(id);
    db.students.add({
      'id': id,
      'coach_id': uid,
      'first_name': p.$1,
      'last_name': p.$2,
      'phone': null,
      'email': null,
      'birth_date': null,
      'level': p.$3,
      'dominant_hand': p.$4,
      'backhand_type': p.$5,
      'goals': p.$6,
      'status': 'active',
      'created_at': _now(),
    });
  }
  db.students.add({
    'id': _id(),
    'coach_id': uid,
    'first_name': 'Àlex',
    'last_name': 'Puig',
    'phone': null,
    'email': null,
    'birth_date': null,
    'level': 'beginner',
    'dominant_hand': 'right',
    'backhand_type': 'two_handed',
    'goals': null,
    'status': 'archived',
    'created_at': _now(),
  });

  final today = DateTime.now();
  DateTime at(int dayOffset, int hour, [int minute = 0]) =>
      DateTime(today.year, today.month, today.day + dayOffset, hour, minute);

  final plan = <(int, int, int, int, String, String)>[
    // (alumno, día relativo, hora, minutos, pista, objetivo)
    (0, -19, 9, 60, 'Pista 2', 'Derecha cruzada'),
    (0, -12, 9, 60, 'Pista 2', 'Saque y resto'),
    (0, -5, 9, 60, 'Pista 2', 'Revés y juego de pies'),
    (1, -14, 11, 90, 'Pista 1', 'Saque liftado'),
    (1, -7, 11, 90, 'Pista 1', 'Saque y resto'),
    (2, -9, 17, 60, 'Pista 3', 'Volea'),
    (2, -4, 17, 60, 'Pista 3', 'Transición a la red'),
    (3, -22, 18, 60, 'Pista 4', 'Empuñaduras'),
    (4, -6, 10, 60, 'Pista 2', 'Consistencia'),
  ];
  final reportsFor = [
    (
      ['forehand', 'footwork'],
      {'forehand': 3, 'footwork': 3},
      3,
      'Golpea tarde cuando la bola viene alta.',
      'Preparación temprana',
    ),
    (['serve', 'return'], {'serve': 3, 'return': 4}, 4, 'Buen resto de derecha.', 'Lanzamiento de bola más estable'),
    (
      ['backhand', 'footwork'],
      {'backhand': 3, 'footwork': 4},
      4,
      'Llega tarde al impacto cuando la bola sube.',
      'Preparación temprana del revés',
    ),
    (['serve'], {'serve': 4}, 4, 'Mejor transferencia de peso.', 'Segundo saque con más efecto'),
    (['serve', 'return'], {'serve': 4, 'return': 3}, 5, 'Gran intensidad.', 'Variar la dirección del saque'),
    (['volley'], {'volley': 3}, 4, 'Raqueta demasiado baja en la volea de revés.', 'Volea de revés alta'),
    (['volley', 'tactics'], {'volley': 4, 'tactics': 3}, 4, 'Sube bien tras el aproach.', 'Elegir mejor cuándo subir'),
    (
      ['forehand', 'backhand'],
      {'forehand': 2, 'backhand': 2},
      3,
      'Primera clase: empuñadura continental.',
      'Repasar empuñaduras',
    ),
    (
      ['forehand', 'fitness'],
      {'forehand': 3, 'fitness': 4},
      4,
      'Peloteo de 20 golpes.',
      'Mantener altura sobre la red',
    ),
  ];
  for (var i = 0; i < plan.length; i++) {
    final p = plan[i];
    final start = at(p.$2, p.$3);
    final sid = _id();
    db.sessions.add({
      'id': sid,
      'coach_id': uid,
      'student_id': ids[p.$1],
      'start_at': start.toUtc().toIso8601String(),
      'end_at': start.add(Duration(minutes: p.$4)).toUtc().toIso8601String(),
      'location': p.$5,
      'planned_goal': p.$6,
      'status': 'completed',
      'created_at': _now(),
    });
    final r = reportsFor[i];
    db.reports.add({
      'id': _id(),
      'session_id': sid,
      'coach_id': uid,
      'focus_areas': r.$1,
      'drills': 'Cruzados 3×10, peloteo dirigido',
      'ratings': r.$2,
      'effort': r.$3,
      'notes': r.$4,
      'next_goals': r.$5,
      'created_at': _now(),
      'updated_at': _now(),
    });
  }

  final upcoming = <(int, int, int, int, int, String, String, String)>[
    // (alumno, día, hora, minuto, duración, pista, objetivo, estado)
    (0, 0, 9, 0, 60, 'Pista 2', 'Revés cruzado con profundidad', 'scheduled'),
    (1, 0, 11, 0, 90, 'Pista 1', 'Saque y resto', 'scheduled'),
    (2, 0, 17, 30, 60, 'Pista 2', 'Volea', 'scheduled'),
    (4, 1, 10, 0, 60, 'Pista 3', 'Derecha invertida', 'scheduled'),
    (0, 2, 9, 0, 60, 'Pista 2', 'Juego de pies', 'scheduled'),
    (1, 3, 11, 0, 90, 'Pista 1', 'Puntos de saque', 'scheduled'),
    (2, 5, 17, 30, 60, 'Pista 3', 'Partido de práctica', 'scheduled'),
    (4, -1, 10, 0, 60, 'Pista 3', 'Consistencia', 'no_show'),
    (1, -2, 11, 0, 90, 'Pista 1', 'Saque', 'cancelled'),
  ];
  for (final u in upcoming) {
    final start = at(u.$2, u.$3, u.$4);
    db.sessions.add({
      'id': _id(),
      'coach_id': uid,
      'student_id': ids[u.$1],
      'start_at': start.toUtc().toIso8601String(),
      'end_at': start.add(Duration(minutes: u.$5)).toUtc().toIso8601String(),
      'location': u.$6,
      'planned_goal': u.$7,
      'status': u.$8,
      'created_at': _now(),
    });
  }
}
