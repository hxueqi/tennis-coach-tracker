import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/codes.dart';
import '../../models/session.dart';
import '../../providers/calendar_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/l10n.dart';
import '../../widgets/common.dart';
import '../../widgets/share_availability_sheet.dart';
import '../sessions/session_detail_screen.dart';
import '../sessions/session_form_screen.dart';

/// A03 · Calendario.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _format = CalendarFormat.week;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<CalendarProvider>().refresh());
  }

  Future<void> _openSession(Session s) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => SessionDetailScreen(sessionId: s.id)));
  }

  Future<void> _newSession(DateTime day) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => SessionFormScreen(initialDate: day)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cal = context.watch<CalendarProvider>();
    final fmt = Fmt(context);
    final day = cal.selectedDay;
    final sessions = cal.sessionsOn(day);
    final isToday = isSameDay(day, DateTime.now());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            _Header(
              focusedDay: cal.focusedDay,
              selectedDay: day,
              format: _format,
              onFormat: (f) => setState(() => _format = f),
              eventsFor: cal.sessionsOn,
              onDaySelected: cal.selectDay,
              onPageChanged: cal.setFocusedDay,
            ),
            if (cal.loading) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
            Expanded(
              child: RefreshIndicator(
                onRefresh: cal.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  children: [
                    SectionHeader(
                      isToday ? '${l.today} · ${fmt.dayLong(day)}' : fmt.dayLong(day),
                      trailing: l.sessionCount(sessions.length),
                    ),
                    if (cal.error != null && sessions.isEmpty)
                      ErrorView(error: cal.error!, onRetry: cal.refresh)
                    else if (sessions.isEmpty && !cal.loading)
                      EmptyState(
                        icon: Icons.event_available_outlined,
                        title: l.noSessionsDay,
                        hint: l.noSessionsDayHint,
                      )
                    else
                      for (final s in sessions) ...[
                        SessionTile(session: s, onTap: () => _openSession(s)),
                        const SizedBox(height: 9),
                      ],
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'fab-calendar',
          tooltip: l.newSession,
          onPressed: () => _newSession(day),
          child: const Icon(Icons.add, size: 32),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.focusedDay,
    required this.selectedDay,
    required this.format,
    required this.onFormat,
    required this.eventsFor,
    required this.onDaySelected,
    required this.onPageChanged,
  });

  final DateTime focusedDay;
  final DateTime selectedDay;
  final CalendarFormat format;
  final ValueChanged<CalendarFormat> onFormat;
  final List<Session> Function(DateTime) eventsFor;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = context.localeTag;
    final white70 = GoogleFonts.barlow(color: AppColors.white.withValues(alpha: .75), fontSize: 12);

    Widget cell(DateTime d, {bool selected = false, bool today = false, bool outside = false}) {
      final fg = selected ? AppColors.greenDark : AppColors.white.withValues(alpha: outside ? .4 : 1);
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.lime : null,
          borderRadius: BorderRadius.circular(12),
          border: today && !selected ? Border.all(color: AppColors.lime.withValues(alpha: .7), width: 1.4) : null,
        ),
        child: Text('${d.day}', style: AppTheme.display(20, color: fg)),
      );
    }

    return Container(
      color: AppColors.green,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${focusedDay.year}',
                          style: GoogleFonts.barlow(color: AppColors.lime, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        Semantics(
                          header: true,
                          child: Text(
                            Fmt(context).monthName(focusedDay),
                            style: AppTheme.display(36, color: AppColors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.shareAvailability,
                    onPressed: () => ShareAvailabilitySheet.show(context),
                    icon: const Icon(Icons.ios_share, color: AppColors.white),
                  ),
                  const SizedBox(width: 4),
                  _FormatToggle(format: format, weekLabel: l.viewWeek, monthLabel: l.viewMonth, onChanged: onFormat),
                ],
              ),
              const SizedBox(height: 10),
              TableCalendar<Session>(
                locale: locale,
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2035, 12, 31),
                focusedDay: focusedDay,
                currentDay: DateTime.now(),
                calendarFormat: format,
                availableCalendarFormats: const {CalendarFormat.month: '', CalendarFormat.week: ''},
                onFormatChanged: onFormat,
                startingDayOfWeek: StartingDayOfWeek.monday,
                headerVisible: false,
                rowHeight: 46,
                daysOfWeekHeight: 22,
                selectedDayPredicate: (d) => isSameDay(d, selectedDay),
                eventLoader: eventsFor,
                onDaySelected: (selected, _) => onDaySelected(selected),
                onPageChanged: onPageChanged,
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: white70,
                  weekendStyle: white70,
                  dowTextFormatter: (d, loc) => DateFormat('EEEEE', loc).format(d).toUpperCase(),
                ),
                calendarStyle: const CalendarStyle(outsideDaysVisible: true, markersMaxCount: 1),
                calendarBuilders: CalendarBuilders<Session>(
                  defaultBuilder: (_, d, _) => cell(d),
                  todayBuilder: (_, d, _) => cell(d, today: true),
                  selectedBuilder: (_, d, _) => cell(d, selected: true, today: isSameDay(d, DateTime.now())),
                  outsideBuilder: (_, d, _) => cell(d, outside: true),
                  markerBuilder: (_, d, events) {
                    if (events.isEmpty) return null;
                    final sel = isSameDay(d, selectedDay);
                    return Positioned(
                      bottom: 6,
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: sel ? AppColors.greenDark : AppColors.lime,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormatToggle extends StatelessWidget {
  const _FormatToggle({
    required this.format,
    required this.weekLabel,
    required this.monthLabel,
    required this.onChanged,
  });

  final CalendarFormat format;
  final String weekLabel;
  final String monthLabel;
  final ValueChanged<CalendarFormat> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, CalendarFormat f) {
      final on = format == f;
      return Semantics(
        button: true,
        selected: on,
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: () => onChanged(f),
          child: Container(
            constraints: const BoxConstraints(minHeight: 38, minWidth: 52),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: on ? AppColors.lime : null, borderRadius: BorderRadius.circular(9)),
            child: Text(
              label,
              style: GoogleFonts.barlow(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: on ? AppColors.greenDark : AppColors.white,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: AppColors.greenDark, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [seg(weekLabel, CalendarFormat.week), seg(monthLabel, CalendarFormat.month)],
      ),
    );
  }
}

/// Fila de sesión en la agenda del día.
class SessionTile extends StatelessWidget {
  const SessionTile({super.key, required this.session, this.onTap});

  final Session session;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = session;
    final inactive = s.status == SessionStatus.cancelled || s.status == SessionStatus.noShow;
    final muted = GoogleFonts.barlow(fontSize: 13, color: AppColors.muted);

    return Opacity(
      opacity: inactive ? .6 : 1,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: IntrinsicHeight(
          child: Row(
            children: [
              SizedBox(
                width: 50,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Fmt(context).time(s.startAt), style: AppTheme.display(20, color: AppColors.graphite)),
                    Text(l.minutes(s.durationMinutes), style: GoogleFonts.barlow(fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),
              Container(
                width: 3,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: s.isScheduled ? AppColors.lime : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      s.student?.fullName ?? '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.barlow(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: s.status == SessionStatus.cancelled ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if ((s.plannedGoal ?? '').isNotEmpty)
                      Text(s.plannedGoal!, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                    if ((s.location ?? '').isNotEmpty)
                      Row(
                        children: [
                          const Icon(Icons.place_outlined, size: 14, color: AppColors.muted),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(s.location!, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(s.status),
            ],
          ),
        ),
      ),
    );
  }
}
