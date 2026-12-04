import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:trazo/l10n/app_localizations.dart';
import 'package:trazo/models/session.dart';
import 'package:trazo/utils/availability_message.dart';
import 'package:trazo/utils/l10n.dart';
import 'package:trazo/widgets/day_availability.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    await initializeDateFormatting('en');
  });

  final day = DateTime(2030, 3, 4); // lunes
  DateTime at(int h, [int m = 0]) => DateTime(2030, 3, 4, h, m);
  Session busy(DateTime a, DateTime b) => Session(id: '$a', studentId: 's', startAt: a, endAt: b);
  final morning = [busy(at(11), at(12, 30)), busy(at(9), at(10))]; // desordenadas a propósito
  final past = DateTime(2030, 1, 1);

  group('freeRanges', () {
    test('gaps between sessions, from 7:00 to 22:00', () {
      final r = freeRanges(day, const Duration(minutes: 60), morning, now: past);
      expect(r, [(at(7), at(9)), (at(10), at(11)), (at(12, 30), at(22))]);
    });

    test('drops gaps shorter than the session length', () {
      final r = freeRanges(day, const Duration(minutes: 90), morning, now: past);
      expect(r, [(at(7), at(9)), (at(12, 30), at(22))]);
    });

    test('today starts at the next half hour', () {
      expect(freeRanges(day, const Duration(minutes: 60), const [], now: at(15, 10)).single, (at(15, 30), at(22)));
      expect(freeRanges(day, const Duration(minutes: 60), const [], now: at(15, 40)).single, (at(16), at(22)));
      expect(freeRanges(day, const Duration(minutes: 60), const [], now: at(21, 30)), isEmpty);
    });

    test('a session already in progress is skipped correctly', () {
      final r = freeRanges(day, const Duration(minutes: 60), morning, now: at(9, 15));
      expect(r.first, (at(10), at(11)));
    });
  });

  group('availabilityMessage', () {
    final es = lookupAppLocalizations(const Locale('es'));
    final days = [day, DateTime(2030, 3, 5)];

    test('lists each day with its free ranges in Spanish', () {
      final text = availabilityMessage(
        l: es,
        fmt: const Fmt.of('es'),
        coachName: 'Carla Gil',
        club: 'Club Tennis Montjuïc',
        minutes: 60,
        days: days,
        ranges: {
          days[0]: [(at(7), at(9)), (at(10), at(11))],
          days[1]: const [],
        },
      );
      final lines = text.split('\n');
      expect(lines.first, 'Horas libres de Carla Gil · Club Tennis Montjuïc');
      expect(lines[1], 'Del Lun 4 mar al Mar 5 mar · clases de 60 min');
      expect(lines, contains('Lun 4 mar: 07:00–09:00 · 10:00–11:00'));
      expect(lines, contains('Mar 5 mar: sin horas libres'));
      expect(lines.last, 'Respóndeme con el día y la hora que prefieras.');
    });

    test('says so when there is no free time at all', () {
      final text = availabilityMessage(
        l: es,
        fmt: const Fmt.of('es'),
        coachName: 'Carla Gil',
        minutes: 60,
        days: days,
        ranges: const {},
      );
      expect(text.split('\n').last, 'Esta semana no me quedan horas libres.');
      expect(text, isNot(contains('·  ')));
    });
  });
}
