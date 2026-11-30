import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/codes.dart';
import '../../models/student.dart';
import '../../providers/students_provider.dart';
import '../../services/student_service.dart';
import '../../utils/l10n.dart';
import '../../utils/pickers.dart';
import '../../utils/ui.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';

/// A08 · Crear / editar alumno.
class StudentFormScreen extends StatefulWidget {
  const StudentFormScreen({super.key, this.studentId});

  /// Alumno a editar, que se carga con E08; `null` = nuevo.
  final String? studentId;

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _goals = TextEditingController();
  DateTime? _birth;
  StudentLevel _level = StudentLevel.intermediate;
  DominantHand _hand = DominantHand.right;
  BackhandType _backhand = BackhandType.twoHanded;
  bool _saving = false;
  bool _dirty = false;

  /// Alumno original en modo edición (E08).
  Student? _student;
  Object? _loadError;

  bool get _editing => widget.studentId != null;

  @override
  void initState() {
    super.initState();
    if (_editing) _load();
    for (final c in [_first, _last, _phone, _email, _goals]) {
      c.addListener(_touch);
    }
  }

  /// E08: carga y rellena los datos del alumno.
  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final s = await context.read<StudentService>().get(widget.studentId!);
      if (!mounted) return;
      _first.text = s.firstName;
      _last.text = s.lastName;
      _phone.text = s.phone ?? '';
      _email.text = s.email ?? '';
      _goals.text = s.goals ?? '';
      setState(() {
        _student = s;
        _birth = s.birthDate;
        _level = s.level;
        _hand = s.dominantHand;
        _backhand = s.backhandType;
        _dirty = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  void _touch() {
    if (!_dirty) setState(() => _dirty = true);
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _phone, _email, _goals]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirth() async {
    final now = DateTime.now();
    final d = await showWheelDatePicker(
      context,
      title: context.l10n.birthDateLabel,
      initial: _birth ?? DateTime(now.year - 20, 1, 1),
      first: DateTime(1920),
      last: now,
    );
    if (d != null) {
      setState(() {
        _birth = d;
        _dirty = true;
      });
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l = context.l10n;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final draft = Student(
      id: widget.studentId ?? '',
      firstName: _first.text,
      lastName: _last.text,
      phone: _phone.text,
      email: _email.text,
      birthDate: _birth,
      level: _level,
      dominantHand: _hand,
      backhandType: _backhand,
      goals: _goals.text,
      status: _student?.status ?? StudentStatus.active,
    );
    try {
      final service = context.read<StudentService>();
      final saved = _editing
          ? await service.update(draft.id, draft.toJson()..remove('status'))
          : await service.create(draft);
      if (!mounted) return;
      context.read<StudentsProvider>().refresh();
      showSnack(context, _editing ? l.studentUpdated : l.studentCreated);
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final opt = ' (${l.optional})';

    if (_editing && _student == null) {
      return FormLoadingScaffold(title: l.studentEditTitle, error: _loadError, onRetry: _load);
    }

    return UnsavedChangesGuard(
      dirty: _dirty && !_saving,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l.cancel,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(_editing ? l.studentEditTitle : l.studentNewTitle),
        ),
        body: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _first,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l.firstNameLabel),
                      validator: (v) => Validators.required(l, v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _last,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l.lastNameLabel),
                      validator: (v) => Validators.required(l, v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Teléfono y fecha de nacimiento en la misma fila, como en el boceto.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l.phoneLabel + opt),
                      validator: (v) => Validators.optionalPhone(l, v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _pickBirth,
                      child: InputDecorator(
                        isEmpty: _birth == null,
                        decoration: InputDecoration(
                          labelText: l.birthDateLabel + opt,
                          suffixIcon: _birth == null
                              ? const Icon(Icons.cake_outlined)
                              : IconButton(
                                  tooltip: l.cancel,
                                  icon: const Icon(Icons.clear),
                                  onPressed: () => setState(() {
                                    _birth = null;
                                    _dirty = true;
                                  }),
                                ),
                        ),
                        child: _birth == null ? null : Text(Fmt(context).numericDate(_birth!)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l.emailLabel + opt),
                validator: (v) => Validators.optionalEmail(l, v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<StudentLevel>(
                initialValue: _level,
                decoration: InputDecoration(labelText: l.levelLabel),
                items: [for (final v in StudentLevel.values) DropdownMenuItem(value: v, child: Text(v.label(l)))],
                onChanged: (v) => setState(() {
                  _level = v ?? _level;
                  _dirty = true;
                }),
              ),
              FieldLabel(l.dominantHandLabel),
              Wrap(
                spacing: 8,
                children: [
                  for (final v in DominantHand.values)
                    ChoiceChip(
                      label: Text(v.label(l)),
                      selected: _hand == v,
                      onSelected: (_) => setState(() {
                        _hand = v;
                        _dirty = true;
                      }),
                    ),
                ],
              ),
              FieldLabel(l.backhandLabel),
              Wrap(
                spacing: 8,
                children: [
                  for (final v in BackhandType.values)
                    ChoiceChip(
                      label: Text(v.label(l)),
                      selected: _backhand == v,
                      onSelected: (_) => setState(() {
                        _backhand = v;
                        _dirty = true;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _goals,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.goalsLabel + opt, alignLabelWithHint: true),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomActionBar(
          children: [PrimaryButton(label: l.saveStudent, loading: _saving, onPressed: _save)],
        ),
      ),
    );
  }
}
