import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:trazo/models/session.dart';
import 'package:trazo/models/session_report.dart';
import 'package:trazo/models/student.dart';
import 'package:trazo/utils/l10n.dart';
import 'package:trazo/utils/report_message.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  final l = lookupAppLocalizations(const Locale('es'));
  const fmt = Fmt.of('es');
  final start = DateTime(2026, 11, 25, 10);

  Session session(SessionReport report) => Session(
    id: 's1',
    studentId: 'st1',
    startAt: start,
    endAt: start.add(const Duration(hours: 1)),
    student: const Student(id: 'st1', firstName: 'Marta', lastName: 'Soler'),
    report: report,
  );

  test('incluye áreas, valoraciones, notas y objetivo para la próxima', () {
    final text = reportMessage(
      l: l,
      fmt: fmt,
      session: session(
        const SessionReport(
          sessionId: 's1',
          focusAreas: ['backhand', 'footwork'],
          ratings: {'backhand': 3, 'footwork': 4},
          effort: 4,
          notes: 'Mejor preparación.',
          nextGoals: 'Revés cruzado',
        ),
      ),
    );
    expect(text, startsWith('Hola Marta, este es el resumen de la clase del'));
    expect(text, contains('Áreas trabajadas: Revés, Juego de pies'));
    expect(text, contains('· Revés: 3/5'));
    expect(text, contains('· Esfuerzo: 4/5'));
    expect(text, contains('Notas:\nMejor preparación.'));
    expect(text, contains('Para la próxima:\nRevés cruzado'));
    expect(text, endsWith(l.reportMsgClosing));
  });

  test('omite los apartados vacíos', () {
    final text = reportMessage(
      l: l,
      fmt: fmt,
      session: session(const SessionReport(sessionId: 's1', focusAreas: ['serve'], notes: '  ')),
    );
    expect(text, isNot(contains('Notas')));
    expect(text, isNot(contains('Ejercicios')));
    expect(text, isNot(contains('/5')));
  });
}
