import '../models/codes.dart';
import '../models/session.dart';
import '../models/session_report.dart';
import 'api_client.dart';

String _utc(DateTime d) => d.toUtc().toIso8601String();

/// E11–E19.
class SessionService {
  SessionService(this._api);
  final ApiClient _api;

  /// E11: sesiones de un periodo del calendario.
  Future<List<Session>> inRange(DateTime from, DateTime to) async {
    final rows = await _api.get(
      'sessions',
      query: {
        'start_at': ['gte.${_utc(from)}', 'lt.${_utc(to)}'],
        'select': '*,students(first_name,last_name)',
        'order': 'start_at.asc',
      },
    );
    return rows.map(Session.fromJson).toList();
  }

  /// E12: detalle con alumno y registro.
  Future<Session> get(String id) async => Session.fromJson(
    ApiClient.single(await _api.get('sessions', query: {'id': 'eq.$id', 'select': '*,students(*),session_reports(*)'})),
  );

  /// E13: historial del alumno. Con `limit: 1` devuelve «La última vez».
  /// `before` limita a sesiones anteriores a una fecha (detalle de una sesión pasada).
  Future<List<Session>> history(String studentId, {int limit = 10, int offset = 0, DateTime? before}) async {
    final rows = await _api.get(
      'sessions',
      query: {
        'student_id': 'eq.$studentId',
        'status': 'eq.${SessionStatus.completed.code}',
        'start_at': ?(before == null ? null : 'lt.${_utc(before)}'),
        'select': '*,session_reports(*)',
        'order': 'start_at.desc',
        'limit': '$limit',
        'offset': '$offset',
      },
    );
    return rows.map(Session.fromJson).toList();
  }

  /// E14: próxima sesión prevista.
  Future<Session?> next(String studentId) async {
    final rows = await _api.get(
      'sessions',
      query: {
        'student_id': 'eq.$studentId',
        'status': 'eq.${SessionStatus.scheduled.code}',
        'start_at': 'gte.${_utc(DateTime.now())}',
        'order': 'start_at.asc',
        'limit': '1',
      },
    );
    return rows.isEmpty ? null : Session.fromJson(rows.first);
  }

  /// E15: ¿hay otra sesión prevista que se solape con [start, end)?
  Future<bool> hasOverlap(DateTime start, DateTime end, {String? excludeId}) async {
    final rows = await _api.get(
      'sessions',
      query: {
        'status': 'eq.${SessionStatus.scheduled.code}',
        'start_at': 'lt.${_utc(end)}',
        'end_at': 'gt.${_utc(start)}',
        'id': ?(excludeId == null ? null : 'neq.$excludeId'),
        'select': 'id',
      },
    );
    return rows.isNotEmpty;
  }

  /// E16.
  Future<Session> create(Session session) async =>
      Session.fromJson(ApiClient.single(await _api.post('sessions', session.toJson())));

  /// E17: editar o cambiar el estado.
  Future<Session> update(String id, Map<String, dynamic> changes) async =>
      Session.fromJson(ApiClient.single(await _api.patch('sessions', query: {'id': 'eq.$id'}, body: changes)));

  Future<Session> setStatus(String id, SessionStatus status) => update(id, {'status': status.code});

  /// E18: crea el registro y completa la sesión en una transacción.
  Future<SessionReport> complete(SessionReport report) async {
    final res = await _api.rpc('complete_session', report.toRpcJson());
    return SessionReport.fromJson((res is List ? res.first : res) as Map<String, dynamic>);
  }

  /// E19.
  Future<SessionReport> updateReport(SessionReport report) async => SessionReport.fromJson(
    ApiClient.single(
      await _api.patch('session_reports', query: {'session_id': 'eq.${report.sessionId}'}, body: report.toPatchJson()),
    ),
  );
}
