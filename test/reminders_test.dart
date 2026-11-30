import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trazo/l10n/app_localizations.dart';
import 'package:trazo/models/codes.dart';
import 'package:trazo/models/session.dart';
import 'package:trazo/models/student.dart';
import 'package:trazo/providers/reminder_provider.dart';
import 'package:trazo/services/api_client.dart';
import 'package:trazo/services/auth_service.dart';
import 'package:trazo/services/reminder_service.dart';
import 'package:trazo/services/session_service.dart';
import 'package:trazo/services/token_storage.dart';

/// Programador en memoria para comprobar qué se programaría en el teléfono.
class FakeScheduler implements ReminderScheduler {
  FakeScheduler({this.granted = true});

  bool granted;
  List<ReminderPlan>? scheduled;
  int cancels = 0;

  @override
  bool get supported => true;
  @override
  Future<void> init({required void Function(String) onTap}) async {}
  @override
  Future<bool> requestPermission() async => granted;
  @override
  Future<void> replaceAll(List<ReminderPlan> plans, {required String channelName}) async => scheduled = plans;
  @override
  Future<void> cancelAll() async {
    cancels++;
    scheduled = null;
  }

  @override
  Future<String?> launchSessionId() async => null;
}

void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final en = lookupAppLocalizations(const Locale('en'));
  final now = DateTime(2030, 3, 4, 8, 0);
  const marta = Student(id: 'st1', firstName: 'Marta', lastName: 'Soler');
  const pau = Student(id: 'st2', firstName: 'Pau', lastName: 'Ferrer');

  Session session(String id, Student st, int hour, {String? place, String? goal, SessionStatus? status}) => Session(
    id: id,
    studentId: st.id,
    startAt: DateTime(2030, 3, 4, hour),
    endAt: DateTime(2030, 3, 4, hour + 1),
    location: place,
    plannedGoal: goal,
    status: status ?? SessionStatus.scheduled,
    student: st,
  );

  group('planReminders', () {
    test('fires lead time before, with place and «La última vez» goal', () {
      final plans = planReminders(
        sessions: [session('s1', marta, 9, place: 'Pista 2', goal: 'Revés cruzado')],
        lastGoals: {'st1': 'Preparación temprana del revés'},
        lead: const Duration(minutes: 30),
        now: now,
        l: es,
      );
      expect(plans, hasLength(1));
      expect(plans.single.at, DateTime(2030, 3, 4, 8, 30));
      expect(plans.single.title, 'Marta Soler · 09:00 en Pista 2');
      expect(plans.single.body, 'Para hoy: Preparación temprana del revés');
      expect(plans.single.sessionId, 's1');
    });

    test('falls back to the planned focus, then to a generic text', () {
      final plans = planReminders(
        sessions: [session('a', marta, 10, goal: 'Volea'), session('b', pau, 12)],
        lastGoals: const {},
        lead: const Duration(minutes: 15),
        now: now,
        l: en,
      );
      expect(plans.map((p) => p.title), ['Marta Soler · 10:00', 'Pau Ferrer · 12:00']);
      expect(plans.first.body, 'Focus: Volea');
      expect(plans.last.body, en.reminderBodyEmpty);
    });

    test('skips past, too-close and non-scheduled sessions, sorted by time', () {
      final plans = planReminders(
        sessions: [
          session('late', pau, 15),
          session('soon', marta, 8), // empieza ya: el aviso habría salido antes de ahora
          session('cancelled', pau, 11, status: SessionStatus.cancelled),
          session('early', marta, 10),
        ],
        lastGoals: const {},
        lead: const Duration(minutes: 30),
        now: now,
        l: es,
      );
      expect(plans.map((p) => p.sessionId), ['early', 'late']);
      expect(plans.map((p) => p.id), [0, 1]);
    });
  });

  group('ReminderProvider', () {
    const base = 'https://demo.supabase.co';

    Future<(ReminderProvider, FakeScheduler)> build({bool granted = true}) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final start = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9);

      final client = MockClient((r) async {
        http.Response json(Object body) =>
            http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});
        if (r.url.path.endsWith('/token')) {
          return json({
            'access_token': 'a',
            'refresh_token': 'r',
            'expires_in': 3600,
            'expires_at': DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
            'user': {'id': 'u1', 'email': 'coach@test.dev'},
          });
        }
        // E13 (historial, limit=1) o E11 (periodo).
        if (r.url.queryParameters['status'] == 'eq.completed') {
          return json([
            {
              'id': 'old',
              'student_id': 'st1',
              'start_at': '2030-01-01T09:00:00Z',
              'end_at': '2030-01-01T10:00:00Z',
              'status': 'completed',
              'session_reports': [
                {
                  'session_id': 'old',
                  'focus_areas': ['backhand'],
                  'ratings': <String, int>{},
                  'next_goals': 'Preparación temprana',
                },
              ],
            },
          ]);
        }
        return json([
          {
            'id': 's1',
            'student_id': 'st1',
            'start_at': start.toUtc().toIso8601String(),
            'end_at': start.add(const Duration(hours: 1)).toUtc().toIso8601String(),
            'status': 'scheduled',
            'location': 'Pista 2',
            'students': {'first_name': 'Marta', 'last_name': 'Soler'},
          },
        ]);
      });
      final auth = AuthService(baseUrl: base, anonKey: 'anon', storage: MemoryTokenStorage(), client: client);
      await auth.signIn(email: 'coach@test.dev', password: 'x');
      final sessions = SessionService(ApiClient(baseUrl: base, anonKey: 'anon', auth: auth, client: client));
      final fake = FakeScheduler(granted: granted);
      return (ReminderProvider(prefs, sessions, fake), fake);
    }

    test('enabling schedules the next sessions with the last goal', () async {
      final (p, fake) = await build();
      expect(await p.setEnabled(true, es), isTrue);
      expect(p.enabled, isTrue);
      expect(fake.scheduled, hasLength(1));
      expect(fake.scheduled!.single.title, 'Marta Soler · 09:00 en Pista 2');
      expect(fake.scheduled!.single.body, 'Para hoy: Preparación temprana');
    });

    test('changing the lead time reschedules', () async {
      final (p, fake) = await build();
      await p.setEnabled(true, es);
      final before = fake.scheduled!.single.at;
      await p.setLead(60, es);
      expect(before.difference(fake.scheduled!.single.at), const Duration(minutes: 30));
    });

    test('permission denied keeps reminders off', () async {
      final (p, fake) = await build(granted: false);
      expect(await p.setEnabled(true, es), isFalse);
      expect(p.enabled, isFalse);
      expect(fake.scheduled, isNull);
    });

    test('turning off cancels everything', () async {
      final (p, fake) = await build();
      await p.setEnabled(true, es);
      await p.setEnabled(false, es);
      expect(fake.scheduled, isNull);
      expect(fake.cancels, greaterThan(0));
    });
  });
}
