import 'codes.dart';
import 'session_report.dart';
import 'student.dart';

/// Una clase individual programada en el calendario.
class Session {
  const Session({
    required this.id,
    required this.studentId,
    required this.startAt,
    required this.endAt,
    this.location,
    this.plannedGoal,
    this.status = SessionStatus.scheduled,
    this.student,
    this.report,
  });

  final String id;
  final String studentId;

  /// Hora local del dispositivo; se envía al servidor en UTC.
  final DateTime startAt;
  final DateTime endAt;
  final String? location;
  final String? plannedGoal;
  final SessionStatus status;
  final Student? student;
  final SessionReport? report;

  int get durationMinutes => endAt.difference(startAt).inMinutes;
  bool get isScheduled => status == SessionStatus.scheduled;
  bool hasStarted([DateTime? now]) => !startAt.isAfter(now ?? DateTime.now());

  factory Session.fromJson(Map<String, dynamic> json) {
    final studentJson = json['students'];
    return Session(
      id: json['id'] as String,
      studentId: (json['student_id'] as String?) ?? '',
      startAt: DateTime.parse(json['start_at'] as String).toLocal(),
      endAt: DateTime.parse(json['end_at'] as String).toLocal(),
      location: json['location'] as String?,
      plannedGoal: json['planned_goal'] as String?,
      status: SessionStatus.fromCode(json['status'] as String?),
      student: studentJson is Map<String, dynamic>
          ? Student.fromJson({'id': json['student_id'], ...studentJson})
          : null,
      report: _report(json['session_reports']),
    );
  }

  Map<String, dynamic> toJson() => {
    'student_id': studentId,
    'start_at': startAt.toUtc().toIso8601String(),
    'end_at': endAt.toUtc().toIso8601String(),
    'location': _blank(location),
    'planned_goal': _blank(plannedGoal),
    'status': status.code,
  };
}

/// PostgREST devuelve la relación 1:1 como objeto, pero aceptamos también lista.
SessionReport? _report(Object? raw) {
  if (raw is Map<String, dynamic>) return SessionReport.fromJson(raw);
  if (raw is List && raw.isNotEmpty && raw.first is Map<String, dynamic>) {
    return SessionReport.fromJson(raw.first as Map<String, dynamic>);
  }
  return null;
}

String? _blank(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
