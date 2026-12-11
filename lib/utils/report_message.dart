import '../models/session.dart';
import 'l10n.dart';

/// Texto del resumen de una sesión completada para enviarlo al alumno
/// (WhatsApp, correo…). El entrenador lo revisa y puede editarlo antes de enviarlo.
String reportMessage({required AppLocalizations l, required Fmt fmt, required Session session}) {
  final r = session.report;
  final name = session.student?.firstName.trim() ?? '';
  var date = fmt.dayShort(session.startAt);
  if (l.localeName == 'es') date = date.toLowerCase(); // «del mié 25 nov», en mitad de la frase
  final lines = <String>[l.reportMsgGreeting(name, date), ''];
  if (r == null) return lines.first;

  if (r.focusAreas.isNotEmpty) {
    lines.add('${l.focusAreasLabel}: ${r.focusAreas.map((a) => areaLabel(l, a)).join(', ')}');
  }
  for (final a in r.focusAreas) {
    if (r.ratings[a] != null) lines.add('· ${areaLabel(l, a)}: ${r.ratings[a]}/5');
  }
  if (r.effort != null) lines.add('· ${l.effortLabel}: ${r.effort}/5');

  void block(String title, String? text) {
    final t = text?.trim() ?? '';
    if (t.isEmpty) return;
    lines
      ..add('')
      ..add('$title:')
      ..add(t);
  }

  block(l.drillsLabel, r.drills);
  block(l.notesLabel, r.notes);
  block(l.forNextTime, r.nextGoals);
  lines
    ..add('')
    ..add(l.reportMsgClosing);
  return lines.join('\n');
}
