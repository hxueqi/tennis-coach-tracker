import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/codes.dart';
import '../../models/session.dart';
import '../../models/student.dart';
import '../../services/api_exception.dart';
import '../../services/session_service.dart';
import '../../services/student_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/l10n.dart';
import '../../utils/refresh.dart';
import '../../utils/ui.dart';
import '../../widgets/common.dart';

/// A04 · Crear / editar sesión.
class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({super.key, this.session, this.initialDate, this.initialStudent});

  /// Sesión a editar (ya cargada con E12 en A05); `null` = nueva.
  final Session? session;
  final DateTime? initialDate;
  final Student? initialStudent;

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  static const _durations = [60, 90, 120];

  final _location = TextEditingController();
  final _goal = TextEditingController();
  Student? _student;
  late DateTime _date;
  late TimeOfDay _time;
  int _duration = 60;
  bool _studentError = false;
  bool _saving = false;
  bool _dirty = false;

  bool get _editing => widget.session != null;

  @override
  void initState() {
    super.initState();
    final s = widget.session;
    if (s != null) {
      _student = s.student;
      _date = DateTime(s.startAt.year, s.startAt.month, s.startAt.day);
      _time = TimeOfDay.fromDateTime(s.startAt);
      _duration = s.durationMinutes;
      _location.text = s.location ?? '';
      _goal.text = s.plannedGoal ?? '';
    } else {
      final now = DateTime.now();
      final d = widget.initialDate ?? now;
      _date = DateTime(d.year, d.month, d.day);
      final isToday = _date == DateTime(now.year, now.month, now.day);
      _time = isToday && now.hour < 22 ? TimeOfDay(hour: now.hour + 1, minute: 0) : const TimeOfDay(hour: 9, minute: 0);
      _student = widget.initialStudent;
    }
    _location.addListener(_touch);
    _goal.addListener(_touch);
  }

  void _touch() {
    if (!_dirty) setState(() => _dirty = true);
  }

  @override
  void dispose() {
    _location.dispose();
    _goal.dispose();
    super.dispose();
  }

  DateTime get _start => DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  Future<void> _pickStudent() async {
    final picked = await showModalBottomSheet<Student>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _StudentPicker(),
    );
    if (picked != null) {
      setState(() {
        _student = picked;
        _studentError = false;
        _dirty = true;
      });
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
    );
    if (d == null) return;
    setState(() {
      _date = d;
      _dirty = true;
    });
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (ctx, child) =>
          MediaQuery(data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (t == null) return;
    setState(() {
      _time = t;
      _dirty = true;
    });
  }

  Future<void> _showOverlap() async {
    final l = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.overlapTitle),
        content: Text(l.overlapBody),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
  }

  Future<void> _save() async {
    final l = context.l10n;
    if (_student == null) {
      setState(() => _studentError = true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final service = context.read<SessionService>();
    final start = _start;
    final end = start.add(Duration(minutes: _duration));
    try {
      if (await service.hasOverlap(start, end, excludeId: widget.session?.id)) {
        if (mounted) await _showOverlap();
        return;
      }
      final draft = Session(
        id: widget.session?.id ?? '',
        studentId: _student!.id,
        startAt: start,
        endAt: end,
        location: _location.text,
        plannedGoal: _goal.text,
        status: widget.session?.status ?? SessionStatus.scheduled,
      );
      if (_editing) {
        final json = draft.toJson()..remove('status');
        await service.update(draft.id, json);
      } else {
        await service.create(draft);
      }
      if (!mounted) return;
      refreshSharedData(context);
      showSnack(context, _editing ? l.sessionUpdated : l.sessionCreated);
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.type == ApiErrorType.overlap) {
        await _showOverlap();
      } else {
        showError(context, e);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt(context);
    final durations = {..._durations, _duration}.toList()..sort();

    return UnsavedChangesGuard(
      dirty: _dirty && !_saving,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l.cancel,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(_editing ? l.sessionEditTitle : l.sessionNewTitle),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _PickerField(
              label: l.studentLabel,
              value: _student?.fullName,
              placeholder: l.selectStudent,
              icon: Icons.person_search_outlined,
              errorText: _studentError ? l.errorRequired : null,
              onTap: _editing ? null : _pickStudent,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _PickerField(
                    label: l.dateLabel,
                    value: fmt.numericDate(_date),
                    icon: Icons.calendar_today_outlined,
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PickerField(
                    label: l.timeLabel,
                    value: fmt.time(_start),
                    icon: Icons.schedule,
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
            FieldLabel(l.durationLabel),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in durations)
                  ChoiceChip(
                    label: Text(l.minutes(d)),
                    selected: _duration == d,
                    onSelected: (_) => setState(() {
                      _duration = d;
                      _dirty = true;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _location,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: '${l.locationLabel} (${l.optional})'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _goal,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: '${l.plannedGoalLabel} (${l.optional})', alignLabelWithHint: true),
            ),
          ],
        ),
        bottomNavigationBar: BottomActionBar(
          children: [PrimaryButton(label: l.saveSession, loading: _saving, onPressed: _save)],
        ),
      ),
    );
  }
}

/// Campo de solo lectura que abre un selector.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    this.value,
    this.placeholder,
    required this.icon,
    this.onTap,
    this.errorText,
  });

  final String label;
  final String? value;
  final String? placeholder;
  final IconData icon;
  final VoidCallback? onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          hintText: placeholder,
          errorText: errorText,
          suffixIcon: Icon(icon, color: onTap == null ? AppColors.muted : AppColors.green),
        ),
        child: value == null
            ? null
            : Text(value!, style: GoogleFonts.barlow(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    ),
  );
}

/// Selector de alumno activo con buscador (E07).
class _StudentPicker extends StatefulWidget {
  const _StudentPicker();

  @override
  State<_StudentPicker> createState() => _StudentPickerState();
}

class _StudentPickerState extends State<_StudentPicker> {
  late Future<List<Student>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = context.read<StudentService>().list(StudentStatus.active);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .7,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  autofocus: false,
                  decoration: InputDecoration(hintText: l.searchStudent, prefixIcon: const Icon(Icons.search)),
                  onChanged: (v) => setState(() => _query = v.toLowerCase().trim()),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Student>>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return ErrorView(
                        error: snap.error!,
                        onRetry: () =>
                            setState(() => _future = context.read<StudentService>().list(StudentStatus.active)),
                      );
                    }
                    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                    final list = snap.data!.where((s) => s.fullName.toLowerCase().contains(_query)).toList();
                    if (snap.data!.isEmpty) {
                      return EmptyState(icon: Icons.groups_outlined, title: l.noActiveStudents);
                    }
                    if (list.isEmpty) return EmptyState(icon: Icons.search_off, title: l.noSearchResults);
                    return ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final s = list[i];
                        return ListTile(
                          minVerticalPadding: 10,
                          leading: InitialsAvatar(s.initials, size: 40),
                          title: Text(s.fullName, style: GoogleFonts.barlow(fontWeight: FontWeight.w600, fontSize: 16)),
                          subtitle: Text(s.level.label(l)),
                          onTap: () => Navigator.of(context).pop(s),
                        );
                      },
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
