import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/codes.dart';
import '../../models/session.dart';
import '../../services/session_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/l10n.dart';
import '../../utils/refresh.dart';
import '../../utils/ui.dart';
import '../../widgets/common.dart';
import '../../widgets/last_time_card.dart';
import '../students/student_detail_screen.dart';
import 'report_form_screen.dart';
import 'session_form_screen.dart';

/// A05 · Detalle de sesión.
class SessionDetailScreen extends StatefulWidget {
  const SessionDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  Session? _session;
  Session? _lastTime;
  Object? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// E12 y E13 (`limit=1`, solo sesiones anteriores a esta).
  Future<void> _load() async {
    setState(() => _error = null);
    final service = context.read<SessionService>();
    try {
      final s = await service.get(widget.sessionId);
      final last = await service.history(s.studentId, limit: 1, before: s.startAt);
      if (!mounted) return;
      setState(() {
        _session = s;
        _lastTime = last.isEmpty ? null : last.first;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _changeStatus(SessionStatus status) async {
    final l = context.l10n;
    final noShow = status == SessionStatus.noShow;
    final ok = await confirmDialog(
      context,
      title: noShow ? l.confirmNoShowTitle : l.confirmCancelTitle,
      body: noShow ? l.confirmNoShowBody : l.confirmCancelBody,
      confirmLabel: noShow ? l.markNoShow : l.cancelSession,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await context.read<SessionService>().setStatus(widget.sessionId, status);
      if (!mounted) return;
      refreshSharedData(context);
      if (noShow) {
        showSnack(context, l.sessionMarkedNoShow);
        await _load();
      } else {
        showSnack(context, l.sessionCancelled);
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(Widget screen, {bool dialog = false}) async {
    final changed = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(fullscreenDialog: dialog, builder: (_) => screen));
    if (changed == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = _session;

    if (s == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.green, foregroundColor: AppColors.white, title: Text(l.sessionTitle)),
        body: Center(
          child: _error != null ? ErrorView(error: _error!, onRetry: _load) : const CircularProgressIndicator(),
        ),
      );
    }

    final student = s.student;
    final started = s.hasStarted();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.green,
          foregroundColor: AppColors.white,
          titleTextStyle: GoogleFonts.barlow(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.white),
          title: Text(l.sessionTitle),
          actions: [
            if (s.isScheduled)
              PopupMenuButton<SessionStatus>(
                enabled: !_busy,
                onSelected: _changeStatus,
                itemBuilder: (_) => [
                  PopupMenuItem(value: SessionStatus.noShow, child: Text(l.markNoShow)),
                  PopupMenuItem(value: SessionStatus.cancelled, child: Text(l.cancelSession)),
                ],
              ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _Header(
                session: s,
                onStudentTap: student == null ? null : () => _open(StudentDetailScreen(studentId: s.studentId)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.plannedGoalLabel, style: GoogleFonts.barlow(fontSize: 13, color: AppColors.muted)),
                          const SizedBox(height: 2),
                          Text(
                            (s.plannedGoal ?? '').isEmpty ? l.noGoal : s.plannedGoal!,
                            style: GoogleFonts.barlow(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (s.status == SessionStatus.completed && s.report != null) ...[
                      LastTimeCard(session: s, title: l.reportSection, nextLabel: l.forNextTime),
                      if ((s.report!.drills ?? '').isNotEmpty) ...[
                        const SizedBox(height: 12),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.drillsLabel, style: GoogleFonts.barlow(fontSize: 13, color: AppColors.muted)),
                              const SizedBox(height: 2),
                              Text(s.report!.drills!, style: GoogleFonts.barlow(fontSize: 15)),
                            ],
                          ),
                        ),
                      ],
                    ] else
                      LastTimeCard(session: _lastTime, nextLabel: l.forToday),
                    if (s.isScheduled && !started) ...[
                      const SizedBox(height: 12),
                      Text(
                        l.logAvailableLater,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.barlow(fontSize: 14, color: AppColors.muted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: switch (s.status) {
          SessionStatus.scheduled => BottomActionBar(
            children: [
              PrimaryButton(
                label: l.logTraining,
                accent: true,
                onPressed: started && !_busy ? () => _open(ReportFormScreen(session: s), dialog: true) : null,
              ),
              OutlinedButton(
                onPressed: _busy ? null : () => _open(SessionFormScreen(session: s), dialog: true),
                child: Text(l.editSession),
              ),
            ],
          ),
          SessionStatus.completed => BottomActionBar(
            children: [
              OutlinedButton(
                onPressed: () => _open(ReportFormScreen(session: s, existing: s.report), dialog: true),
                child: Text(l.editReport),
              ),
            ],
          ),
          _ => null,
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.session, this.onStudentTap});

  final Session session;
  final VoidCallback? onStudentTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt(context);
    final s = session;
    final st = s.student;
    final subtitle = st == null ? '' : '${st.level.label(l)} · ${st.backhandType.longLabel(l)}';

    Widget meta(String t) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppColors.greenDark, borderRadius: BorderRadius.circular(9)),
      child: Text(
        t,
        style: GoogleFonts.barlow(color: AppColors.white, fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );

    return Container(
      color: AppColors.green,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onStudentTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  InitialsAvatar(st?.initials ?? '?', size: 50),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(st?.fullName ?? '—', style: AppTheme.display(28, color: AppColors.white)),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: GoogleFonts.barlow(fontSize: 13, color: AppColors.white.withValues(alpha: .85)),
                          ),
                      ],
                    ),
                  ),
                  StatusChip(s.status, onDark: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              meta(fmt.dayShort(s.startAt)),
              meta(fmt.timeRange(s.startAt, s.endAt)),
              if ((s.location ?? '').isNotEmpty) meta(s.location!),
            ],
          ),
        ],
      ),
    );
  }
}
