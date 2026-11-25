/// Registro de entrenamiento de una sesión completada.
class SessionReport {
  const SessionReport({
    this.id,
    required this.sessionId,
    required this.focusAreas,
    this.drills,
    this.ratings = const {},
    this.effort,
    this.notes,
    this.nextGoals,
  });

  final String? id;
  final String sessionId;

  /// Códigos de área (`backhand`, `footwork`…), en el orden en que se eligieron.
  final List<String> focusAreas;
  final String? drills;

  /// Código de área → valoración de 1 a 5.
  final Map<String, int> ratings;
  final int? effort;
  final String? notes;
  final String? nextGoals;

  factory SessionReport.fromJson(Map<String, dynamic> json) => SessionReport(
    id: json['id'] as String?,
    sessionId: (json['session_id'] as String?) ?? '',
    focusAreas: ((json['focus_areas'] as List?) ?? const []).map((e) => e.toString()).toList(),
    drills: json['drills'] as String?,
    ratings: _ratings(json['ratings']),
    effort: (json['effort'] as num?)?.toInt(),
    notes: json['notes'] as String?,
    nextGoals: json['next_goals'] as String?,
  );

  Map<String, dynamic> _content() => {
    'focus_areas': focusAreas,
    'drills': _blank(drills),
    'ratings': {
      for (final a in focusAreas)
        if (ratings[a] != null) a: ratings[a],
    },
    'effort': effort,
    'notes': _blank(notes),
    'next_goals': _blank(nextGoals),
  };

  /// Cuerpo de E18 (`rpc/complete_session`).
  Map<String, dynamic> toRpcJson() => {'session_id': sessionId, ..._content()};

  /// Cuerpo de E19 (PATCH `session_reports`).
  Map<String, dynamic> toPatchJson() => _content();
}

Map<String, int> _ratings(Object? raw) {
  if (raw is! Map) return const {};
  return {
    for (final e in raw.entries)
      if (e.value is num) e.key.toString(): (e.value as num).toInt(),
  };
}

String? _blank(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
