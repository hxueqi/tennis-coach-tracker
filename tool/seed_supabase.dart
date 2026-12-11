// Crea el entrenador de ejemplo y sus datos en un proyecto Supabase real.
//
//   dart run tool/seed_supabase.dart            # usa supabase.env.json
//   dart run tool/seed_supabase.dart --reset    # borra antes los alumnos (y en cascada sus sesiones)
//   dart run tool/seed_supabase.dart --reset --date=2026-12-18   # fechas alrededor de otro día
//
// Usa solo la clave pública (anon) y la API REST, igual que la app: los datos
// se crean con la sesión del entrenador y las reglas RLS se aplican como siempre.
// Los entrenamientos pasados se crean como sesiones previstas y se completan con
// la función complete_session (E18), el mismo camino que sigue la app.

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const demoEmail = 'demo@trazo.app';
const demoPassword = 'trazo1234';

late String base;
late String anonKey;
late String token;

Map<String, String> get headers => {
  'apikey': anonKey,
  'Authorization': 'Bearer $token',
  'Content-Type': 'application/json',
  'Prefer': 'return=representation',
};

Future<dynamic> call(String method, String path, [Object? body]) async {
  final req = http.Request(method, Uri.parse('$base$path'))..headers.addAll(headers);
  if (body != null) req.body = jsonEncode(body);
  final res = await http.Response.fromStream(await req.send());
  if (res.statusCode >= 400) throw StateError('$method $path → ${res.statusCode} ${res.body}');
  return res.body.isEmpty ? null : jsonDecode(res.body);
}

Future<Map<String, dynamic>?> auth(String path, Map<String, dynamic> body) async {
  final res = await http.post(
    Uri.parse('$base/auth/v1/$path'),
    headers: {'apikey': anonKey, 'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  if (res.statusCode >= 400) return null;
  return jsonDecode(res.body) as Map<String, dynamic>;
}

String utc(DateTime d) => d.toUtc().toIso8601String();

Future<void> main(List<String> args) async {
  final env = jsonDecode(File('supabase.env.json').readAsStringSync()) as Map<String, dynamic>;
  base = (env['SUPABASE_URL'] as String).replaceAll(RegExp(r'/$'), '');
  anonKey = env['SUPABASE_ANON_KEY'] as String;

  // E02, o E01 si la cuenta aún no existe.
  var session = await auth('token?grant_type=password', {'email': demoEmail, 'password': demoPassword});
  if (session == null) {
    session = await auth('signup', {
      'email': demoEmail,
      'password': demoPassword,
      'data': {'full_name': 'Carla Gil'},
    });
    if (session == null || session['access_token'] == null) {
      throw StateError('No se pudo crear la cuenta de ejemplo (¿está activada la confirmación de correo?).');
    }
    stdout.writeln('Cuenta creada: $demoEmail');
  } else {
    stdout.writeln('Sesión iniciada: $demoEmail');
  }
  token = session['access_token'] as String;
  final uid = (session['user'] as Map)['id'] as String;

  // E06: perfil del entrenador (la fila la crea el trigger handle_new_user).
  await call('PATCH', '/rest/v1/coaches?id=eq.$uid', {'full_name': 'Carla Gil', 'club': 'Club Tennis Montjuïc'});

  final existing = await call('GET', '/rest/v1/students?select=id') as List;
  if (existing.isNotEmpty) {
    if (!args.contains('--reset')) {
      stdout.writeln('La cuenta ya tiene ${existing.length} alumnos. Usa --reset para volver a crearlos.');
      return;
    }
    await call('DELETE', '/rest/v1/students?coach_id=eq.$uid');
    stdout.writeln('Datos anteriores borrados.');
  }

  // E09: alumnos.
  final people = [
    ('Marta', 'Soler', 'intermediate', 'right', 'two_handed', 'Ganar profundidad con el revés cruzado.', 'active'),
    ('Pau', 'Ferrer', 'advanced', 'right', 'one_handed', 'Primer saque más consistente para torneos.', 'active'),
    ('Laia', 'Vidal', 'competition', 'left', 'two_handed', 'Mejorar el juego en la red.', 'active'),
    ('Joan', 'Riba', 'beginner', 'right', 'two_handed', null, 'active'),
    ('Núria', 'Costa', 'intermediate', 'left', 'one_handed', 'Consistencia desde el fondo.', 'active'),
    ('Àlex', 'Puig', 'beginner', 'right', 'two_handed', null, 'archived'),
  ];
  final students = await call('POST', '/rest/v1/students', [
    for (final p in people)
      {
        'first_name': p.$1,
        'last_name': p.$2,
        'level': p.$3,
        'dominant_hand': p.$4,
        'backhand_type': p.$5,
        'goals': p.$6,
        'status': p.$7,
      },
  ]) as List;
  final ids = [for (final s in students) s['id'] as String];
  stdout.writeln('${ids.length} alumnos creados.');

  // Las fechas son relativas a hoy, o al día de --date=AAAA-MM-DD (p. ej. el de la presentación).
  final dateArg = args.where((a) => a.startsWith('--date=')).map((a) => a.substring(7)).firstOrNull;
  final today = dateArg == null ? DateTime.now() : DateTime.parse(dateArg);
  DateTime at(int day, int hour, [int minute = 0]) => DateTime(today.year, today.month, today.day + day, hour, minute);

  // Historial: sesión prevista en el pasado (E16) + registro con complete_session (E18).
  final history = [
    (
      0,
      -19,
      9,
      60,
      'Pista 2',
      'Derecha cruzada',
      ['forehand', 'footwork'],
      {'forehand': 3, 'footwork': 3},
      3,
      'Golpea tarde cuando la bola viene alta.',
      'Preparación temprana',
    ),
    (
      0,
      -12,
      9,
      60,
      'Pista 2',
      'Saque y resto',
      ['serve', 'return'],
      {'serve': 3, 'return': 4},
      4,
      'Buen resto de derecha.',
      'Lanzamiento de bola más estable',
    ),
    (
      0,
      -5,
      9,
      60,
      'Pista 2',
      'Revés y juego de pies',
      ['backhand', 'footwork'],
      {'backhand': 3, 'footwork': 4},
      4,
      'Llega tarde al impacto cuando la bola sube.',
      'Preparación temprana del revés',
    ),
    (
      1,
      -14,
      11,
      90,
      'Pista 1',
      'Saque liftado',
      ['serve'],
      {'serve': 4},
      4,
      'Mejor transferencia de peso.',
      'Segundo saque con más efecto',
    ),
    (
      1,
      -7,
      11,
      90,
      'Pista 1',
      'Saque y resto',
      ['serve', 'return'],
      {'serve': 4, 'return': 3},
      5,
      'Gran intensidad.',
      'Variar la dirección del saque',
    ),
    (
      2,
      -9,
      17,
      60,
      'Pista 3',
      'Volea',
      ['volley'],
      {'volley': 3},
      4,
      'Raqueta demasiado baja en la volea de revés.',
      'Volea de revés alta',
    ),
    (
      2,
      -4,
      17,
      60,
      'Pista 3',
      'Transición a la red',
      ['volley', 'tactics'],
      {'volley': 4, 'tactics': 3},
      4,
      'Sube bien tras el aproach.',
      'Elegir mejor cuándo subir',
    ),
    (
      3,
      -22,
      18,
      60,
      'Pista 4',
      'Empuñaduras',
      ['forehand', 'backhand'],
      {'forehand': 2, 'backhand': 2},
      3,
      'Primera clase: empuñadura continental.',
      'Repasar empuñaduras',
    ),
    (
      4,
      -6,
      10,
      60,
      'Pista 2',
      'Consistencia',
      ['forehand', 'fitness'],
      {'forehand': 3, 'fitness': 4},
      4,
      'Peloteo de 20 golpes.',
      'Mantener altura sobre la red',
    ),
  ];
  for (final h in history) {
    final start = at(h.$2, h.$3);
    final created = await call('POST', '/rest/v1/sessions', {
      'student_id': ids[h.$1],
      'start_at': utc(start),
      'end_at': utc(start.add(Duration(minutes: h.$4))),
      'location': h.$5,
      'planned_goal': h.$6,
    }) as List;
    await call('POST', '/rest/v1/rpc/complete_session', {
      'session_id': created.first['id'],
      'focus_areas': h.$7,
      'drills': 'Cruzados 3×10, peloteo dirigido',
      'ratings': h.$8,
      'effort': h.$9,
      'notes': h.$10,
      'next_goals': h.$11,
    });
  }
  stdout.writeln('${history.length} entrenamientos registrados.');

  // Sesiones de esta semana y dos pasadas sin registro (no presentado y cancelada).
  final upcoming = [
    (0, 0, 9, 0, 60, 'Pista 2', 'Revés cruzado con profundidad', 'scheduled'),
    (1, 0, 11, 0, 90, 'Pista 1', 'Saque y resto', 'scheduled'),
    (2, 0, 17, 30, 60, 'Pista 2', 'Volea', 'scheduled'),
    (4, 1, 10, 0, 60, 'Pista 3', 'Derecha invertida', 'scheduled'),
    (0, 2, 9, 0, 60, 'Pista 2', 'Juego de pies', 'scheduled'),
    (1, 3, 11, 0, 90, 'Pista 1', 'Puntos de saque', 'scheduled'),
    (2, 5, 17, 30, 60, 'Pista 3', 'Partido de práctica', 'scheduled'),
    (3, 4, 18, 0, 60, 'Pista 4', 'Empuñaduras y derecha', 'scheduled'),
    (0, 7, 9, 0, 60, 'Pista 2', 'Revés en carrera', 'scheduled'),
    (1, 8, 11, 0, 90, 'Pista 1', 'Resto agresivo', 'scheduled'),
    (2, 9, 17, 30, 60, 'Pista 3', 'Volea y remate', 'scheduled'),
    (4, 10, 10, 0, 60, 'Pista 2', 'Consistencia desde el fondo', 'scheduled'),
    (4, -1, 10, 0, 60, 'Pista 3', 'Consistencia', 'no_show'),
    (1, -2, 11, 0, 90, 'Pista 1', 'Saque', 'cancelled'),
  ];
  await call('POST', '/rest/v1/sessions', [
    for (final u in upcoming)
      {
        'student_id': ids[u.$1],
        'start_at': utc(at(u.$2, u.$3, u.$4)),
        'end_at': utc(at(u.$2, u.$3, u.$4).add(Duration(minutes: u.$5))),
        'location': u.$6,
        'planned_goal': u.$7,
        'status': u.$8,
      },
  ]);
  stdout.writeln('${upcoming.length} sesiones más creadas. Listo: $demoEmail / $demoPassword');
}
