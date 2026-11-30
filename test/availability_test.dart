import 'package:flutter_test/flutter_test.dart';
import 'package:trazo/models/session.dart';
import 'package:trazo/widgets/day_availability.dart';

void main() {
  final day = DateTime(2030, 3, 4);
  DateTime at(int h, [int m = 0]) => DateTime(2030, 3, 4, h, m);
  Session busy(DateTime a, DateTime b) => Session(id: '$a', studentId: 's', startAt: a, endAt: b);

  final morning = [busy(at(9), at(10)), busy(at(11), at(12, 30))];
  final past = DateTime(2030, 1, 1);

  test('free times skip booked slots and fit before the end of the day', () {
    final free = freeStartTimes(day, const Duration(minutes: 60), morning, now: past);
    expect(free.first, at(7));
    expect(free, contains(at(8)));
    expect(free, isNot(contains(at(8, 30)))); // acabaría a las 9:30, dentro de la sesión de las 9
    expect(free, isNot(contains(at(9, 30))));
    expect(free, contains(at(10)));
    expect(free, isNot(contains(at(10, 30))));
    expect(free, contains(at(12, 30)));
    expect(free.last, at(21)); // la última hora de 60 min acaba a las 22:00
  });

  test('longer sessions get fewer free times', () {
    final free = freeStartTimes(day, const Duration(minutes: 120), morning, now: past);
    expect(free, isNot(contains(at(10))));
    expect(free.last, at(20));
  });

  test('times already past today are not offered', () {
    final free = freeStartTimes(day, const Duration(minutes: 60), const [], now: at(15, 10));
    expect(free.first, at(15, 30));
  });

  test('conflictWith finds the overlapping session and allows back-to-back', () {
    expect(conflictWith(at(9, 30), at(10, 30), morning)?.startAt, at(9));
    expect(conflictWith(at(10), at(11), morning), isNull);
  });
}
