import 'l10n.dart';

/// Texto con las horas libres de varios días, listo para enviar a los alumnos
/// (WhatsApp, correo…). Función pura: no consulta nada, solo da formato.
String availabilityMessage({
  required AppLocalizations l,
  required Fmt fmt,
  required String coachName,
  String? club,
  required int minutes,
  required List<DateTime> days,
  required Map<DateTime, List<(DateTime, DateTime)>> ranges,
}) {
  final heading = l.shareHeading(coachName.trim()) + ((club ?? '').trim().isEmpty ? '' : ' · ${club!.trim()}');
  final lines = <String>[heading, l.shareWeek(fmt.dayShort(days.first), fmt.dayShort(days.last), minutes), ''];
  final anyFree = days.any((d) => (ranges[d] ?? const []).isNotEmpty);
  if (!anyFree) {
    lines.add(l.shareNoneAtAll);
  } else {
    for (final d in days) {
      final free = ranges[d] ?? const [];
      final text = free.isEmpty ? l.shareNone : free.map((r) => fmt.timeRange(r.$1, r.$2)).join(' · ');
      lines.add('${fmt.dayShort(d)}: $text');
    }
    lines
      ..add('')
      ..add(l.shareReply);
  }
  return lines.join('\n');
}
