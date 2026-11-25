class Coach {
  const Coach({required this.id, required this.fullName, this.phone, this.club});

  final String id;
  final String fullName;
  final String? phone;
  final String? club;

  factory Coach.fromJson(Map<String, dynamic> json) => Coach(
    id: json['id'] as String,
    fullName: (json['full_name'] as String?) ?? '',
    phone: json['phone'] as String?,
    club: json['club'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'full_name': fullName.trim(),
    'phone': _blankToNull(phone),
    'club': _blankToNull(club),
  };
}

String? _blankToNull(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();

/// Iniciales a partir de un nombre («Carla Gil» → «CG»).
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  String firstChar(String s) => String.fromCharCode(s.runes.first);
  final first = firstChar(parts.first);
  final last = parts.length > 1 ? firstChar(parts.last) : '';
  return (first + last).toUpperCase();
}
