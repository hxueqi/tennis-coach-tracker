import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/calendar_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/students_provider.dart';
import 'l10n.dart';

/// Tras guardar cambios, recarga el calendario y la lista de alumnos
/// (sus fechas de última y próxima sesión dependen de las sesiones)
/// y vuelve a programar los recordatorios.
void refreshSharedData(BuildContext context) {
  context.read<CalendarProvider>().refresh();
  final students = context.read<StudentsProvider>();
  if (students.loaded) students.refresh();
  context.read<ReminderProvider>().sync(context.l10n);
}
