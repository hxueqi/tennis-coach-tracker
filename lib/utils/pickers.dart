import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import 'l10n.dart';

/// Selectores de rueda al estilo de iOS, en una hoja inferior con «Cancelar» y «Aceptar».
/// Se usan para la fecha y la hora de la sesión (A04) y la fecha de nacimiento (A08).

/// Devuelve la fecha elegida (sin hora) o `null` si se cancela.
Future<DateTime?> showWheelDatePicker(
  BuildContext context, {
  required String title,
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) async {
  var value = _clamp(DateTime(initial.year, initial.month, initial.day), first, last);
  final ok = await _showWheelSheet(
    context,
    title: title,
    picker: CupertinoDatePicker(
      mode: CupertinoDatePickerMode.date,
      initialDateTime: value,
      minimumDate: first,
      maximumDate: last,
      onDateTimeChanged: (d) => value = d,
    ),
  );
  return ok ? DateTime(value.year, value.month, value.day) : null;
}

/// Devuelve la hora elegida (formato 24 h, en saltos de [minuteInterval] minutos) o `null` si se cancela.
Future<TimeOfDay?> showWheelTimePicker(
  BuildContext context, {
  required String title,
  required TimeOfDay initial,
  int minuteInterval = 5,
}) async {
  final minute = (initial.minute ~/ minuteInterval) * minuteInterval;
  var value = DateTime(2000, 1, 1, initial.hour, minute);
  final ok = await _showWheelSheet(
    context,
    title: title,
    picker: CupertinoDatePicker(
      mode: CupertinoDatePickerMode.time,
      use24hFormat: true,
      minuteInterval: minuteInterval,
      initialDateTime: value,
      onDateTimeChanged: (d) => value = d,
    ),
  );
  return ok ? TimeOfDay(hour: value.hour, minute: value.minute) : null;
}

DateTime _clamp(DateTime d, DateTime first, DateTime last) => d.isBefore(first) ? first : (d.isAfter(last) ? last : d);

Future<bool> _showWheelSheet(BuildContext context, {required String title, required Widget picker}) async {
  final l = context.l10n;
  final result = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: AppColors.white,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 52,
            child: Row(
              children: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.barlow(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.graphite),
                  ),
                ),
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.done)),
              ],
            ),
          ),
          const Divider(height: 1),
          SizedBox(
            height: 216,
            child: CupertinoTheme(
              data: CupertinoThemeData(
                primaryColor: AppColors.green,
                textTheme: CupertinoTextThemeData(
                  dateTimePickerTextStyle: GoogleFonts.barlow(fontSize: 22, color: AppColors.graphite),
                ),
              ),
              child: picker,
            ),
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}
