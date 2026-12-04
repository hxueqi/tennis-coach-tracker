import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/coach.dart';
import '../models/session.dart';
import '../providers/auth_provider.dart';
import '../services/coach_service.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/availability_message.dart';
import '../utils/l10n.dart';
import '../utils/ui.dart';
import 'common.dart';
import 'day_availability.dart';

/// A03 · «Compartir disponibilidad»: prepara un mensaje con las horas libres de la semana
/// para enviarlo a los alumnos por WhatsApp, correo, etc. (hoja de compartir del sistema).
/// Los alumnos responden por ese mismo canal; la app no crea reservas.
class ShareAvailabilitySheet extends StatefulWidget {
  const ShareAvailabilitySheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const ShareAvailabilitySheet(),
  );

  @override
  State<ShareAvailabilitySheet> createState() => _ShareAvailabilitySheetState();
}

class _ShareAvailabilitySheetState extends State<ShareAvailabilitySheet> {
  static const _durations = [60, 90, 120];

  bool _nextWeek = false;
  int _minutes = 60;
  Coach? _coach;
  List<Session>? _sessions;
  Object? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Días que entran en el mensaje: de hoy al domingo, o la semana siguiente entera.
  List<DateTime> get _days {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final first = _nextWeek ? monday.add(const Duration(days: 7)) : today;
    final last = monday.add(Duration(days: _nextWeek ? 13 : 6));
    return [for (var d = first; !d.isAfter(last); d = DateTime(d.year, d.month, d.day + 1)) d];
  }

  /// E05 (nombre y club) y E11 (sesiones de esos días).
  Future<void> _load() async {
    final id = ++_request;
    final days = _days;
    setState(() {
      _sessions = null;
      _error = null;
    });
    try {
      final coach = _coach ?? await context.read<CoachService>().get(context.read<AuthProvider>().userId);
      if (!mounted) return;
      final sessions = await context.read<SessionService>().inRange(days.first, days.last.add(const Duration(days: 1)));
      if (!mounted || id != _request) return;
      setState(() {
        _coach = coach;
        _sessions = sessions.where((s) => s.isScheduled).toList();
      });
    } catch (e) {
      if (mounted && id == _request) setState(() => _error = e);
    }
  }

  String _message(BuildContext context) {
    final days = _days;
    final sessions = _sessions ?? const <Session>[];
    final length = Duration(minutes: _minutes);
    return availabilityMessage(
      l: context.l10n,
      fmt: Fmt(context),
      coachName: _coach?.fullName ?? '',
      club: _coach?.club,
      minutes: _minutes,
      days: days,
      ranges: {
        for (final d in days)
          d: freeRanges(d, length, [
            for (final s in sessions)
              if (DateUtils.isSameDay(s.startAt, d)) s,
          ]),
      },
    );
  }

  Future<void> _share(String text, BuildContext buttonContext) async {
    final box = buttonContext.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: context.l10n.shareSubject,
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ready = _sessions != null && _coach != null;
    final text = ready ? _message(context) : '';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.shareAvailability, style: AppTheme.display(26, color: AppColors.green)),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l.shareThisWeek)),
                ButtonSegment(value: true, label: Text(l.shareNextWeek)),
              ],
              selected: {_nextWeek},
              onSelectionChanged: (v) {
                setState(() => _nextWeek = v.first);
                _load();
              },
            ),
            FieldLabel(l.shareLength),
            Wrap(
              spacing: 8,
              children: [
                for (final d in _durations)
                  ChoiceChip(
                    label: Text(l.minutes(d)),
                    selected: _minutes == d,
                    onSelected: (_) => setState(() => _minutes = d),
                  ),
              ],
            ),
            FieldLabel(l.sharePreview),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .38, minHeight: 120),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: _error != null && !ready
                    ? Center(
                        child: ErrorView(error: _error!, onRetry: _load),
                      )
                    : !ready
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        child: SelectableText(
                          text,
                          style: GoogleFonts.barlow(fontSize: 15, height: 1.45, color: AppColors.graphite),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: !ready
                        ? null
                        : () async {
                            await Clipboard.setData(ClipboardData(text: text));
                            if (context.mounted) showSnack(context, l.shareCopied);
                          },
                    icon: const Icon(Icons.copy_rounded),
                    label: Text(l.shareCopy),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Builder(
                    builder: (buttonContext) => FilledButton.icon(
                      onPressed: !ready ? null : () => _share(text, buttonContext),
                      icon: const Icon(Icons.ios_share),
                      label: Text(l.shareSend),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
