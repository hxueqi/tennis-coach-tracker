import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/session.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/l10n.dart';
import 'common.dart';

/// Horario en el que se proponen horas libres.
const kDayStartHour = 7;
const kDayEndHour = 22;

/// Horas de inicio libres cada 30 min para una sesión de [duration] en el día [day],
/// sin solaparse con [busy] y, si es hoy, a partir de ahora.
List<DateTime> freeStartTimes(DateTime day, Duration duration, List<Session> busy, {DateTime? now}) {
  final result = <DateTime>[];
  final limit = DateTime(day.year, day.month, day.day, kDayEndHour);
  final current = now ?? DateTime.now();
  for (
    var t = DateTime(day.year, day.month, day.day, kDayStartHour);
    !t.add(duration).isAfter(limit);
    t = t.add(const Duration(minutes: 30))
  ) {
    if (t.isBefore(current)) continue;
    final end = t.add(duration);
    if (busy.every((b) => !(t.isBefore(b.endAt) && end.isAfter(b.startAt)))) result.add(t);
  }
  return result;
}

/// Franjas libres del día [day] entre las 7:00 y las 22:00 en las que cabe una clase de
/// [minLength], sin las sesiones de [busy]. Si el día es hoy, empiezan en la próxima media hora.
List<(DateTime, DateTime)> freeRanges(DateTime day, Duration minLength, List<Session> busy, {DateTime? now}) {
  final dayStart = DateTime(day.year, day.month, day.day, kDayStartHour);
  final dayEnd = DateTime(day.year, day.month, day.day, kDayEndHour);
  var cursor = dayStart;
  final current = now ?? DateTime.now();
  if (current.isAfter(cursor)) cursor = _nextHalfHour(current);
  if (!cursor.isBefore(dayEnd)) return const [];

  final sorted = [...busy]..sort((a, b) => a.startAt.compareTo(b.startAt));
  final result = <(DateTime, DateTime)>[];
  void addGap(DateTime from, DateTime to) {
    if (!to.difference(from).isNegative && to.difference(from) >= minLength) result.add((from, to));
  }

  for (final b in sorted) {
    if (!b.endAt.isAfter(cursor)) continue;
    if (!b.startAt.isBefore(dayEnd)) break;
    addGap(cursor, b.startAt.isBefore(dayEnd) ? b.startAt : dayEnd);
    if (b.endAt.isAfter(cursor)) cursor = b.endAt;
  }
  if (cursor.isBefore(dayEnd)) addGap(cursor, dayEnd);
  return result;
}

/// La siguiente hora en punto o y media (la misma si ya lo es).
DateTime _nextHalfHour(DateTime t) {
  final base = DateTime(t.year, t.month, t.day, t.hour);
  final exact = t.second == 0 && t.millisecond == 0 && t.microsecond == 0;
  if (t.minute == 0 && exact) return base;
  if (t.minute < 30 || (t.minute == 30 && exact)) return base.add(const Duration(minutes: 30));
  return base.add(const Duration(hours: 1));
}

/// Primera sesión ocupada que se solapa con [start, end), o `null`.
Session? conflictWith(DateTime start, DateTime end, List<Session> busy) {
  for (final b in busy) {
    if (start.isBefore(b.endAt) && end.isAfter(b.startAt)) return b;
  }
  return null;
}

/// A04 · Agenda del día elegido: franja horaria con las sesiones previstas,
/// la hora elegida y botones con las horas libres. Así el entrenador ve sus huecos
/// antes de guardar y no necesita el aviso de solapamiento.
class DayAvailability extends StatelessWidget {
  const DayAvailability({
    super.key,
    required this.day,
    required this.busy,
    required this.start,
    required this.duration,
    required this.onPick,
    this.loading = false,
    this.error,
    this.onRetry,
  });

  final DateTime day;

  /// Sesiones previstas ese día (sin la que se está editando); `null` mientras carga.
  final List<Session>? busy;
  final DateTime start;
  final Duration duration;
  final ValueChanged<DateTime> onPick;
  final bool loading;
  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt(context);
    final muted = GoogleFonts.barlow(fontSize: 13, color: AppColors.muted);

    final children = <Widget>[
      Text(l.availabilityTitle(fmt.dayShort(day)), style: AppTheme.display(20, color: AppColors.green)),
    ];

    final busy = this.busy;
    if (error != null && busy == null) {
      children.add(
        Row(
          children: [
            Expanded(child: Text(errorMessage(l, error!), style: muted)),
            if (onRetry != null) TextButton(onPressed: onRetry, child: Text(l.retry)),
          ],
        ),
      );
    } else if (busy == null) {
      children.add(const LinearProgressIndicator(minHeight: 2));
    } else {
      final end = start.add(duration);
      final clash = conflictWith(start, end, busy);
      final free = freeStartTimes(day, duration, busy);

      children.add(_Timeline(day: day, busy: busy, start: start, end: end, clash: clash != null));
      if (busy.isEmpty) {
        children.add(Text(l.dayFree, style: muted));
      } else {
        for (final b in busy) {
          children.add(
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: AppColors.greenDark, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Text(fmt.timeRange(b.startAt, b.endAt), style: GoogleFonts.barlow(fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(b.student?.fullName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                ),
              ],
            ),
          );
        }
      }
      if (clash != null) {
        children.add(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: AppColors.claySoft, borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.clay, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.slotConflict(clash.student?.fullName ?? '—', fmt.timeRange(clash.startAt, clash.endAt)),
                    style: GoogleFonts.barlow(fontSize: 14, color: const Color(0xFF8E3D1C)),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      children.add(FieldLabel(l.freeTimesLabel(duration.inMinutes)));
      if (free.isEmpty) {
        children.add(Text(l.noFreeTimes, style: muted));
      } else {
        children.add(
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in free)
                ChoiceChip(
                  label: Text(fmt.time(t)),
                  selected: t == start,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => onPick(t),
                ),
            ],
          ),
        );
      }
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 10), children[i]],
        ],
      ),
    );
  }
}

/// Franja de 07:00 a 22:00: bloques ocupados en verde oscuro y la sesión nueva en lima
/// (o en arcilla si se solapa).
class _Timeline extends StatelessWidget {
  const _Timeline({required this.day, required this.busy, required this.start, required this.end, required this.clash});

  final DateTime day;
  final List<Session> busy;
  final DateTime start;
  final DateTime end;
  final bool clash;

  @override
  Widget build(BuildContext context) {
    final dayStart = DateTime(day.year, day.month, day.day, kDayStartHour);
    const span = (kDayEndHour - kDayStartHour) * 60.0;
    double pos(DateTime t) => (t.difference(dayStart).inMinutes / span).clamp(0.0, 1.0);

    return Semantics(
      excludeSemantics: true,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              Widget block(DateTime a, DateTime b, Color color) {
                final left = pos(a) * w;
                final width = ((pos(b) - pos(a)) * w).clamp(3.0, w);
                return Positioned(
                  left: left,
                  width: width,
                  top: 0,
                  bottom: 0,
                  child: Container(color: color),
                );
              }

              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 26,
                  child: Stack(
                    children: [
                      Positioned.fill(child: Container(color: AppColors.ivory)),
                      for (final b in busy) block(b.startAt, b.endAt, AppColors.greenDark),
                      block(start, end, clash ? AppColors.clay : AppColors.lime),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var h = kDayStartHour; h <= kDayEndHour; h += 3)
                Text('$h:00', style: GoogleFonts.barlow(fontSize: 11, color: AppColors.muted)),
            ],
          ),
        ],
      ),
    );
  }
}
