import 'package:flutter/foundation.dart';

import '../models/codes.dart';
import '../models/student.dart';
import '../services/student_service.dart';

/// Lista de alumnos (A07). La búsqueda filtra en local, sin llamada de red.
class StudentsProvider extends ChangeNotifier {
  StudentsProvider(this._service);

  final StudentService _service;

  StudentStatus _filter = StudentStatus.active;
  List<Student> _students = const [];
  bool _loading = false;
  bool _loaded = false;
  Object? _error;
  int _request = 0;

  StudentStatus get filter => _filter;
  List<Student> get students => _students;
  bool get loading => _loading;
  bool get loaded => _loaded;
  Object? get error => _error;

  List<Student> search(String query) {
    final q = _normalize(query);
    if (q.isEmpty) return _students;
    return _students.where((s) => _normalize(s.fullName).contains(q)).toList();
  }

  Future<void> setFilter(StudentStatus filter) async {
    if (filter == _filter) return;
    _filter = filter;
    _students = const [];
    await refresh();
  }

  Future<void> refresh() async {
    final id = ++_request;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final list = await _service.list(_filter);
      if (id != _request) return;
      _students = list;
      _loaded = true;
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
    _students = const [];
    _loaded = false;
    _filter = StudentStatus.active;
    _error = null;
  }
}

/// Minúsculas y sin acentos, para que «jose» encuentre «José».
String _normalize(String s) {
  const from = 'áàäâãéèëêíìïîóòöôõúùüûñç';
  const to = 'aaaaaeeeeiiiiooooouuuunc';
  final lower = s.toLowerCase().trim();
  final buf = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    buf.write(i >= 0 ? to[i] : ch);
  }
  return buf.toString();
}
