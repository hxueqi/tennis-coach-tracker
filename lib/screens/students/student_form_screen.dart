import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/coach.dart' show initialsOf;
import '../../models/codes.dart';
import '../../models/student.dart';
import '../../providers/students_provider.dart';
import '../../services/photo_service.dart';
import '../../services/student_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/l10n.dart';
import '../../utils/pickers.dart';
import '../../utils/ui.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';
import '../../widgets/student_avatar.dart';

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

  /// Foto nueva elegida y aún sin subir, o petición de quitar la actual.
  Uint8List? _newPhoto;
  bool _removePhoto = false;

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

  bool get _hasPhoto => _newPhoto != null || (!_removePhoto && (_student?.photoPath ?? '').isNotEmpty);

  /// Cámara, galería o quitar la foto. La foto se reduce a 800 px y se sube al guardar.
  Future<void> _pickPhoto() async {
    final l = context.l10n;
    final picker = ImagePicker();
    final canUseCamera = picker.supportsImageSource(ImageSource.camera);
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canUseCamera)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l.photoCamera),
                onTap: () => Navigator.pop(ctx, 'camera'),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l.photoGallery),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            if (_hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.clay),
                title: Text(l.photoRemove, style: const TextStyle(color: AppColors.clay)),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'remove') {
      setState(() {
        _newPhoto = null;
        _removePhoto = true;
        _dirty = true;
      });
      return;
    }
    try {
      final file = await picker.pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 82,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _newPhoto = bytes;
        _removePhoto = false;
        _dirty = true;
      });
    } catch (_) {
      if (mounted) showSnack(context, l.photoPickFailed);
    }
  }

  /// Sube la foto nueva o quita la anterior, después de guardar el alumno.
  /// Devuelve el alumno actualizado, o `null` si la foto falló (el alumno ya está guardado).
  Future<Student?> _savePhoto(StudentService service, PhotoService photos, Student saved) async {
    final old = _student?.photoPath;
    final changed = _newPhoto != null || (_removePhoto && old != null);
    if (!changed) return saved;
    try {
      final path = _newPhoto == null ? null : await photos.upload(saved.id, _newPhoto!);
      final updated = await service.setPhoto(saved.id, path);
      if (old != null && old != path) await photos.remove(old);
      return updated;
    } catch (_) {
      return null;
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
    final service = context.read<StudentService>();
    final photos = context.read<PhotoService>();
    final students = context.read<StudentsProvider>();
    try {
      final saved = _editing
          ? await service.update(draft.id, draft.toJson()..remove('status'))
          : await service.create(draft);
      final withPhoto = await _savePhoto(service, photos, saved);
      if (!mounted) return;
      students.refresh();
      showSnack(context, withPhoto == null ? l.photoUploadFailed : (_editing ? l.studentUpdated : l.studentCreated));
      Navigator.of(context).pop(withPhoto ?? saved);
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
              _PhotoHeader(
                newPhoto: _newPhoto,
                student: _removePhoto ? null : _student,
                names: Listenable.merge([_first, _last]),
                initials: () => initialsOf('${_first.text} ${_last.text}'),
                hasPhoto: _hasPhoto,
                onTap: _saving ? null : _pickPhoto,
              ),
              const SizedBox(height: 16),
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

/// Foto (o iniciales) del alumno en A08, con el botón para añadirla o cambiarla.
class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({
    required this.newPhoto,
    required this.student,
    required this.names,
    required this.initials,
    required this.hasPhoto,
    required this.onTap,
  });

  final Uint8List? newPhoto;
  final Student? student;
  final Listenable names;
  final String Function() initials;
  final bool hasPhoto;
  final VoidCallback? onTap;

  static const _size = 96.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final current = student;
    final Widget avatar;
    if (newPhoto != null) {
      avatar = PhotoCircle(bytes: newPhoto!, size: _size);
    } else if (current != null && (current.photoPath ?? '').isNotEmpty) {
      avatar = StudentAvatar(student: current, size: _size);
    } else {
      avatar = ListenableBuilder(
        listenable: names,
        builder: (_, _) {
          final text = initials();
          return InitialsAvatar(text.isEmpty ? '?' : text, size: _size);
        },
      );
    }
    return Center(
      child: Column(
        children: [
          Semantics(
            button: true,
            label: hasPhoto ? l.photoChange : l.photoAdd,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Stack(
                children: [
                  avatar,
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.ivory, width: 3),
                      ),
                      child: const Icon(Icons.photo_camera_outlined, color: AppColors.white, size: 17),
                    ),
                  ),
                ],
              ),
            ),
          ),
          TextButton(onPressed: onTap, child: Text(hasPhoto ? l.photoChange : l.photoAdd)),
        ],
      ),
    );
  }
}
