import 'codes.dart';
import 'coach.dart' show initialsOf;

class Student {
  const Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.email,
    this.birthDate,
    this.level = StudentLevel.intermediate,
    this.dominantHand = DominantHand.right,
    this.backhandType = BackhandType.twoHanded,
    this.goals,
    this.status = StudentStatus.active,
    this.photoPath,
    this.lastSessionAt,
    this.nextSessionAt,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? email;
  final DateTime? birthDate;
  final StudentLevel level;
  final DominantHand dominantHand;
  final BackhandType backhandType;
  final String? goals;
  final StudentStatus status;

  /// Ruta de la foto en Storage (`student-photos`), o `null` si no tiene.
  final String? photoPath;

  /// Solo en la vista `student_overview`.
  final DateTime? lastSessionAt;
  final DateTime? nextSessionAt;

  String get fullName => '$firstName $lastName'.trim();
  String get initials => initialsOf('$firstName $lastName');
  bool get isArchived => status == StudentStatus.archived;

  /// Tolera objetos parciales, p. ej. `students(first_name,last_name)` embebido en una sesión.
  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: (json['id'] as String?) ?? '',
    firstName: (json['first_name'] as String?) ?? '',
    lastName: (json['last_name'] as String?) ?? '',
    phone: json['phone'] as String?,
    email: json['email'] as String?,
    birthDate: _date(json['birth_date']),
    level: StudentLevel.fromCode(json['level'] as String?),
    dominantHand: DominantHand.fromCode(json['dominant_hand'] as String?),
    backhandType: BackhandType.fromCode(json['backhand_type'] as String?),
    goals: json['goals'] as String?,
    status: StudentStatus.fromCode(json['status'] as String?),
    photoPath: json['photo_path'] as String?,
    lastSessionAt: _timestamp(json['last_session_at']),
    nextSessionAt: _timestamp(json['next_session_at']),
  );

  Map<String, dynamic> toJson() => {
    'first_name': firstName.trim(),
    'last_name': lastName.trim(),
    'phone': _blank(phone),
    'email': _blank(email),
    'birth_date': birthDate == null ? null : _isoDate(birthDate!),
    'level': level.code,
    'dominant_hand': dominantHand.code,
    'backhand_type': backhandType.code,
    'goals': _blank(goals),
    'status': status.code,
  };
}

String? _blank(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();

DateTime? _date(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;

DateTime? _timestamp(Object? raw) => raw is String ? DateTime.tryParse(raw)?.toLocal() : null;

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
