import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trazo/models/codes.dart';
import 'package:trazo/models/coach.dart';
import 'package:trazo/models/session.dart';
import 'package:trazo/models/session_report.dart';
import 'package:trazo/models/student.dart';
import 'package:trazo/providers/locale_provider.dart';
import 'package:trazo/services/api_exception.dart';

void main() {
  group('Student', () {
    test('lee la vista student_overview y genera iniciales', () {
      final s = Student.fromJson({
        'id': 's1',
        'first_name': 'Núria',
        'last_name': 'Costa',
        'level': 'competition',
        'dominant_hand': 'left',
        'backhand_type': 'one_handed',
        'status': 'archived',
        'birth_date': '2001-04-09',
        'last_session_at': '2026-11-04T09:00:00Z',
        'next_session_at': null,
      });
      expect(s.fullName, 'Núria Costa');
      expect(s.initials, 'NC');
      expect(s.level, StudentLevel.competition);
      expect(s.dominantHand, DominantHand.left);
      expect(s.backhandType, BackhandType.oneHanded);
      expect(s.isArchived, isTrue);
      expect(s.lastSessionAt!.isUtc, isFalse);
      expect(s.nextSessionAt, isNull);
    });

    test('envía códigos neutros y vacíos como null', () {
      final json = const Student(id: '', firstName: ' Pau ', lastName: 'Ferrer', phone: '  ', goals: '').toJson();
      expect(json['first_name'], 'Pau');
      expect(json['phone'], isNull);
      expect(json['goals'], isNull);
      expect(json['level'], 'intermediate');
      expect(json['backhand_type'], 'two_handed');
      expect(json.containsKey('id'), isFalse);
    });

    test('valores desconocidos usan el valor por defecto', () {
      expect(StudentLevel.fromCode('pro'), StudentLevel.intermediate);
      expect(SessionStatus.fromCode('no_show'), SessionStatus.noShow);
    });
  });

  group('Session', () {
    test('lee alumno embebido y registro 1:1 como objeto o lista', () {
      final base = {
        'id': 'x',
        'student_id': 's1',
        'start_at': '2026-11-10T08:00:00Z',
        'end_at': '2026-11-10T09:30:00Z',
        'status': 'completed',
        'students': {'first_name': 'Marta', 'last_name': 'Soler'},
      };
      final report = {
        'session_id': 'x',
        'focus_areas': ['backhand', 'footwork'],
        'ratings': {'backhand': 3, 'footwork': 4},
        'effort': 4,
      };
      final a = Session.fromJson({...base, 'session_reports': report});
      final b = Session.fromJson({
        ...base,
        'session_reports': [report],
      });
      expect(a.student!.id, 's1');
      expect(a.student!.fullName, 'Marta Soler');
      expect(a.durationMinutes, 90);
      expect(a.report!.ratings['footwork'], 4);
      expect(b.report!.focusAreas, ['backhand', 'footwork']);
      expect(Session.fromJson({...base, 'session_reports': null}).report, isNull);
    });

    test('envía las fechas en UTC', () {
      final local = DateTime(2026, 11, 10, 9);
      final json = Session(
        id: '',
        studentId: 's1',
        startAt: local,
        endAt: local.add(const Duration(hours: 1)),
      ).toJson();
      expect(json['start_at'], local.toUtc().toIso8601String());
      expect(json['status'], 'scheduled');
    });
  });

  test('SessionReport descarta valoraciones de áreas no seleccionadas', () {
    const r = SessionReport(sessionId: 'x', focusAreas: ['serve'], ratings: {'serve': 4, 'volley': 2}, notes: ' ');
    final json = r.toRpcJson();
    expect(json['session_id'], 'x');
    expect(json['ratings'], {'serve': 4});
    expect(json['notes'], isNull);
    expect(r.toPatchJson().containsKey('session_id'), isFalse);
  });

  test('initialsOf', () {
    expect(initialsOf('Carla Gil Puig'), 'CP');
    expect(initialsOf('àlex'), 'À');
    expect(initialsOf('  '), '?');
  });

  group('Idioma', () {
    test('usa el idioma del teléfono si es español o inglés', () {
      expect(LocaleProvider.resolve(const [Locale('en', 'GB')]), const Locale('en'));
      expect(LocaleProvider.resolve(const [Locale('es', 'ES')]), const Locale('es'));
    });

    test('cualquier otro idioma cae en español', () {
      expect(LocaleProvider.resolve(const [Locale('ca'), Locale('de')]), const Locale('es'));
      expect(LocaleProvider.resolve(const [Locale('ca'), Locale('en')]), const Locale('en'));
      expect(LocaleProvider.resolve(null), const Locale('es'));
    });
  });

  group('ApiException', () {
    test('clasifica errores de Auth', () {
      expect(ApiException.fromAuth(400, {'error_code': 'invalid_credentials'}).type, ApiErrorType.invalidCredentials);
      expect(ApiException.fromAuth(422, {'msg': 'User already registered'}).type, ApiErrorType.emailTaken);
      expect(ApiException.fromAuth(400, {'error_code': 'refresh_token_not_found'}).type, ApiErrorType.sessionExpired);
      expect(
        ApiException.fromAuth(400, {'error': 'invalid_grant', 'error_description': 'Invalid Refresh Token'}).type,
        ApiErrorType.sessionExpired,
      );
    });

    test('clasifica errores de PostgREST', () {
      expect(ApiException.fromRest(409, {'code': '23P01'}).type, ApiErrorType.overlap);
      expect(
        ApiException.fromRest(400, {'code': 'P0001', 'message': 'session_not_available'}).type,
        ApiErrorType.sessionNotAvailable,
      );
      expect(ApiException.fromRest(500, null).type, ApiErrorType.server);
    });
  });

  test('Student lee photo_path y no lo envía en toJson', () {
    final s = Student.fromJson({'id': 'a', 'first_name': 'Ana', 'last_name': 'Ruiz', 'photo_path': 'u1/a-1.jpg'});
    expect(s.photoPath, 'u1/a-1.jpg');
    expect(Student.fromJson({'id': 'b', 'first_name': 'B', 'last_name': 'C'}).photoPath, isNull);
    expect(s.toJson().containsKey('photo_path'), isFalse);
  });
}
