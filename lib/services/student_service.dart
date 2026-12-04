import '../models/codes.dart';
import '../models/student.dart';
import 'api_client.dart';

/// E07–E10.
class StudentService {
  StudentService(this._api);
  final ApiClient _api;

  /// E07: alumnos con su última y próxima sesión.
  Future<List<Student>> list(StudentStatus status) async {
    final rows = await _api.get(
      'student_overview',
      query: {'status': 'eq.${status.code}', 'order': 'last_name.asc,first_name.asc'},
    );
    return rows.map(Student.fromJson).toList();
  }

  /// E08.
  Future<Student> get(String id) async =>
      Student.fromJson(ApiClient.single(await _api.get('students', query: {'id': 'eq.$id', 'select': '*'})));

  /// E09.
  Future<Student> create(Student student) async =>
      Student.fromJson(ApiClient.single(await _api.post('students', student.toJson())));

  /// E10.
  Future<Student> update(String id, Map<String, dynamic> changes) async =>
      Student.fromJson(ApiClient.single(await _api.patch('students', query: {'id': 'eq.$id'}, body: changes)));

  Future<Student> setStatus(String id, StudentStatus status) => update(id, {'status': status.code});

  /// E10: guarda o quita la ruta de la foto del alumno.
  Future<Student> setPhoto(String id, String? photoPath) => update(id, {'photo_path': photoPath});
}
