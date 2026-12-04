import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/codes.dart';
import '../../models/session.dart';
import '../../models/student.dart';
import '../../providers/students_provider.dart';
import '../../services/session_service.dart';
import '../../services/student_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/l10n.dart';
import '../../utils/ui.dart';
import '../../widgets/student_avatar.dart';
import '../../widgets/common.dart';
import '../../widgets/last_time_card.dart';
import '../sessions/session_detail_screen.dart';
import '../sessions/session_form_screen.dart';
import 'student_form_screen.dart';

/// A09 · Ficha del alumno: datos, próxima sesión, «La última vez» e historial.
class StudentDetailScreen extends StatefulWidget {
  const StudentDetailScreen({super.key, required this.studentId});

  final String studentId;

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  static const _page = 10;

  Student? _student;
  Session? _next;
  final List<Session> _history = [];
  bool _hasMore = true;
  bool _loadingMore = false;
  Object? _error;
  bool _changed = false;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) _loadMore();
    });
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// E08, E14 y E13.
  Future<void> _load() async {
    setState(() => _error = null);
    final sessions = context.read<SessionService>();
    try {
      final results = await Future.wait([
        context.read<StudentService>().get(widget.studentId),
        sessions.next(widget.studentId),
        sessions.history(widget.studentId, limit: _page),
      ]);
      if (!mounted) return;
      final history = results[2] as List<Session>;
      setState(() {
        _student = results[0] as Student;
        _next = results[1] as Session?;
        _history
          ..clear()
          ..addAll(history);
        _hasMore = history.length == _page;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Carga progresiva de 10 en 10.
  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore || _student == null) return;
    setState(() => _loadingMore = true);
    try {
      final more = await context.read<SessionService>().history(
        widget.studentId,
        limit: _page,
        offset: _history.length,
      );
      if (!mounted) return;
      setState(() {
        _history.addAll(more);
        _hasMore = more.length == _page;
      });
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _push(Widget screen, {bool dialog = false}) async {
    final result = await Navigator.of(context)
        .push<Object>(MaterialPageRoute(fullscreenDialog: dialog, builder: (_) => screen));
    if (mounted) {
      if (result != null) _changed = true;
      _load();
    }
  }

  Future<void> _toggleArchive() async {
    final s = _student!;
    final l = context.l10n;
    final archive = !s.isArchived;
    final ok = await confirmDialog(
      context,
      title: archive ? l.confirmArchiveTitle(s.fullName) : l.confirmReactivateTitle(s.fullName),
      body: archive ? l.confirmArchiveBody : null,
      confirmLabel: archive ? l.archiveStudent : l.reactivateStudent,
      destructive: archive,
    );
    if (!ok || !mounted) return;
    try {
      await context.read<StudentService>().setStatus(s.id, archive ? StudentStatus.archived : StudentStatus.active);
      if (!mounted) return;
      context.read<StudentsProvider>().refresh();
      showSnack(context, archive ? l.studentArchived : l.studentReactivated);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = _student;

    if (s == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.green, foregroundColor: AppColors.white),
        body: Center(
          child: _error != null ? ErrorView(error: _error!, onRetry: _load) : const CircularProgressIndicator(),
        ),
      );
    }

    final fmt = Fmt(context);
    final last = _history.isEmpty ? null : _history.first;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && _changed) context.read<StudentsProvider>().refresh();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.green,
            foregroundColor: AppColors.white,
            actions: [
              IconButton(
                tooltip: l.editStudent,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _push(StudentFormScreen(studentId: s.id), dialog: true),
              ),
              PopupMenuButton<int>(
                onSelected: (_) => _toggleArchive(),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 0, child: Text(s.isArchived ? l.reactivateStudent : l.archiveStudent)),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              controller: _scroll,
              padding: EdgeInsets.zero,
              children: [
                Container(
                  color: AppColors.green,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: Row(
                    children: [
                      StudentAvatar(student: s, size: 54, muted: s.isArchived),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.fullName, style: AppTheme.display(30, color: AppColors.white)),
                            Text(
                              '${s.level.label(l)} · ${s.dominantHand.label(l)} · ${s.backhandType.longLabel(l)}',
                              style: GoogleFonts.barlow(fontSize: 13, color: AppColors.white.withValues(alpha: .85)),
                            ),
                            if (s.isArchived) ...[
                              const SizedBox(height: 6),
                              Pill(
                                l.archivedBadge,
                                background: AppColors.claySoft,
                                foreground: const Color(0xFF8E3D1C),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        onTap: _next == null ? null : () => _push(SessionDetailScreen(sessionId: _next!.id)),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.nextSessionLabel,
                                    style: GoogleFonts.barlow(fontSize: 13, color: AppColors.muted),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _next == null
                                        ? l.noUpcoming
                                        : '${fmt.dayShort(_next!.startAt)} · ${fmt.time(_next!.startAt)}'
                                              '${(_next!.location ?? '').isEmpty ? '' : ' · ${_next!.location}'}',
                                    style: GoogleFonts.barlow(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            if (_next != null) const Icon(Icons.chevron_right, color: AppColors.green),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      LastTimeCard(
                        session: last,
                        nextLabel: l.forNextTime,
                        showNotes: false,
                        onTap: last == null ? null : () => _push(SessionDetailScreen(sessionId: last.id)),
                      ),
                      if ((s.goals ?? '').isNotEmpty) ...[
                        const SizedBox(height: 12),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.goalsLabel, style: GoogleFonts.barlow(fontSize: 13, color: AppColors.muted)),
                              const SizedBox(height: 2),
                              Text(s.goals!, style: GoogleFonts.barlow(fontSize: 15)),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      SectionHeader(l.historyLabel),
                      if (_history.isEmpty)
                        Text(l.historyEmpty, style: GoogleFonts.barlow(fontSize: 14, color: AppColors.muted))
                      else
                        for (final h in _history) ...[
                          _HistoryRow(
                            session: h,
                            onTap: () => _push(SessionDetailScreen(sessionId: h.id)),
                          ),
                          const SizedBox(height: 7),
                        ],
                      if (_loadingMore)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: s.isArchived
              ? null
              : BottomActionBar(
                  children: [
                    PrimaryButton(
                      label: l.scheduleSession,
                      accent: true,
                      onPressed: () => _push(SessionFormScreen(initialStudent: s), dialog: true),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.session, required this.onTap});

  final Session session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = session.report;
    final areas = r == null ? '' : r.focusAreas.map((a) => areaLabel(l, a)).join(', ');
    final avg = (r == null || r.ratings.isEmpty)
        ? null
        : (r.ratings.values.reduce((a, b) => a + b) / r.ratings.length).round();

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Fmt(context).dayShort(session.startAt),
                  style: GoogleFonts.barlow(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                if (areas.isNotEmpty)
                  Text(
                    areas,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.barlow(fontSize: 13, color: AppColors.muted),
                  ),
              ],
            ),
          ),
          if (avg != null) RatingBars(avg),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
        ],
      ),
    );
  }
}
