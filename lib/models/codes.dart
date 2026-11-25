/// Valores que se guardan en la base de datos como códigos neutros
/// y se traducen solo al mostrarlos (ver «Idiomas de la app»).
library;

T _fromCode<T extends Enum>(List<T> values, String Function(T) code, String? raw, T fallback) {
  for (final v in values) {
    if (code(v) == raw) return v;
  }
  return fallback;
}

enum SessionStatus {
  scheduled('scheduled'),
  completed('completed'),
  cancelled('cancelled'),
  noShow('no_show');

  const SessionStatus(this.code);
  final String code;

  static SessionStatus fromCode(String? raw) => _fromCode(values, (v) => v.code, raw, scheduled);
}

enum StudentStatus {
  active('active'),
  archived('archived');

  const StudentStatus(this.code);
  final String code;

  static StudentStatus fromCode(String? raw) => _fromCode(values, (v) => v.code, raw, active);
}

enum StudentLevel {
  beginner('beginner'),
  intermediate('intermediate'),
  advanced('advanced'),
  competition('competition');

  const StudentLevel(this.code);
  final String code;

  static StudentLevel fromCode(String? raw) => _fromCode(values, (v) => v.code, raw, intermediate);
}

enum DominantHand {
  right('right'),
  left('left');

  const DominantHand(this.code);
  final String code;

  static DominantHand fromCode(String? raw) => _fromCode(values, (v) => v.code, raw, right);
}

enum BackhandType {
  oneHanded('one_handed'),
  twoHanded('two_handed');

  const BackhandType(this.code);
  final String code;

  static BackhandType fromCode(String? raw) => _fromCode(values, (v) => v.code, raw, twoHanded);
}

/// Áreas de trabajo del tenis. En el futuro vendrán de la tabla `sport_areas`.
enum FocusArea {
  forehand('forehand'),
  backhand('backhand'),
  serve('serve'),
  volley('volley'),
  returnOfServe('return'),
  footwork('footwork'),
  tactics('tactics'),
  fitness('fitness');

  const FocusArea(this.code);
  final String code;

  static FocusArea? tryParse(String raw) {
    for (final v in values) {
      if (v.code == raw) return v;
    }
    return null;
  }
}
