import 'package:flutter/foundation.dart';

import '../models/session.dart';
import '../services/session_service.dart';

DateTime dayKey(DateTime d) => DateTime(d.year, d.month, d.day);

/// Sesiones del periodo visible del calendario (A03).
class CalendarProvider extends ChangeNotifier {
  CalendarProvider(this._service);

  final SessionService _service;

  DateTime _selectedDay = dayKey(DateTime.now());
  DateTime _focusedDay = dayKey(DateTime.now());
  final Map<DateTime, List<Session>> _byDay = {};
  (DateTime, DateTime)? _loadedRange;
  bool _loading = false;
  Object? _error;
  int _request = 0;

  DateTime get selectedDay => _selectedDay;
  DateTime get focusedDay => _focusedDay;
  bool get loading => _loading;
  Object? get error => _error;

  List<Session> sessionsOn(DateTime day) => _byDay[dayKey(day)] ?? const [];

  void selectDay(DateTime day) {
    _selectedDay = dayKey(day);
    _focusedDay = dayKey(day);
    notifyListeners();
    _ensureLoaded();
  }

  void setFocusedDay(DateTime day) {
    _focusedDay = dayKey(day);
    _ensureLoaded();
  }

  /// Carga el mes visible, con una semana de margen a cada lado.
  (DateTime, DateTime) _rangeFor(DateTime day) {
    final first = DateTime(day.year, day.month, 1);
    final next = DateTime(day.year, day.month + 1, 1);
    return (first.subtract(const Duration(days: 7)), next.add(const Duration(days: 7)));
  }

  void _ensureLoaded() {
    final r = _loadedRange;
    final week = _focusedDay.add(const Duration(days: 6));
    if (r != null && !_focusedDay.isBefore(r.$1) && week.isBefore(r.$2)) return;
    refresh();
  }

  Future<void> refresh() async {
    final range = _rangeFor(_focusedDay);
    final id = ++_request;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final sessions = await _service.inRange(range.$1, range.$2);
      if (id != _request) return;
      _byDay.clear();
      for (final s in sessions) {
        _byDay.putIfAbsent(dayKey(s.startAt), () => []).add(s);
      }
      _loadedRange = range;
    } catch (e) {
      if (id != _request) return;
      _error = e;
    } finally {
      if (id == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void reset() {
    _byDay.clear();
    _loadedRange = null;
    _selectedDay = dayKey(DateTime.now());
    _focusedDay = _selectedDay;
    _error = null;
  }
}
