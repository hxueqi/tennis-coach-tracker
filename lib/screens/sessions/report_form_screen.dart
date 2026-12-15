import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/codes.dart';
import '../../models/session.dart';
import '../../models/session_report.dart';
import '../../services/media_service.dart';
import '../../services/session_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/l10n.dart';
import '../../utils/media_limits.dart';
import '../../utils/refresh.dart';
import '../../utils/ui.dart';
import '../../widgets/common.dart';
import '../../widgets/session_media.dart';

/// A06 · Registrar entrenamiento. Pensado para completarse en menos de un minuto.
class ReportFormScreen extends StatefulWidget {
  /// Registro nuevo de una sesión ya cargada en A05.
  ReportFormScreen.create({super.key, required Session this.session}) : sessionId = session.id, editing = false;

  /// Edición de un registro existente: se carga con E12.
  const ReportFormScreen.edit({super.key, required this.sessionId}) : session = null, editing = true;

  final String sessionId;
  final Session? session;
  final bool editing;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _drills = TextEditingController();
  final _notes = TextEditingController();
  final _next = TextEditingController();
  final List<String> _areas = [];
  final Map<String, int> _ratings = {};
  int? _effort;

  /// Fotos y vídeos: los ya guardados que se conservan y los nuevos que aún no se han subido.
  final List<MediaItem> _media = [];
  final List<PendingMedia> _pending = [];
  final List<String> _removed = [];

  bool _areasError = false;
  bool _saving = false;
  bool _dirty = false;

  Session? _session;
  Object? _loadError;

  bool get _editing => widget.editing;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    if (_editing) _load();
    for (final c in [_drills, _notes, _next]) {
      c.addListener(() {
        if (!_dirty) setState(() => _dirty = true);
      });
    }
  }

  /// E12: rellena el formulario con el registro existente.
  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final s = await context.read<SessionService>().get(widget.sessionId);
      if (!mounted) return;
      final r = s.report;
      _drills.text = r?.drills ?? '';
      _notes.text = r?.notes ?? '';
      _next.text = r?.nextGoals ?? '';
      setState(() {
        _session = s;
        _areas
          ..clear()
          ..addAll(r?.focusAreas ?? const []);
        _ratings
          ..clear()
          ..addAll(r?.ratings ?? const {});
        _effort = r?.effort;
        _media
          ..clear()
          ..addAll(r?.media ?? const []);
        _dirty = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  @override
  void dispose() {
    _drills.dispose();
    _notes.dispose();
    _next.dispose();
    super.dispose();
  }

  void _toggle(String code, bool on) => setState(() {
    _dirty = true;
    _areasError = false;
    if (on) {
      _areas.add(code);
    } else {
      _areas.remove(code);
      _ratings.remove(code);
    }
  });

  int _count(MediaType type) =>
      _media.where((m) => m.type == type).length + _pending.where((p) => p.type == type).length;

  /// Hoja con las cuatro opciones. Las fotos se reducen al elegirlas; los vídeos se graban
  /// con un máximo de 30 s y se rechazan si pesan más de 20 MB.
  Future<void> _addMedia() async {
    final l = context.l10n;
    final picker = ImagePicker();
    final camera = picker.supportsImageSource(ImageSource.camera);
    final photosLeft = _count(MediaType.image) < MediaLimits.maxPhotos;
    final videosLeft = _count(MediaType.video) < MediaLimits.maxVideos;

    ListTile option(String value, IconData icon, String title, bool enabled) => ListTile(
      enabled: enabled,
      leading: Icon(icon),
      title: Text(title),
      onTap: () => Navigator.pop(context, value),
    );

    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (camera) option('photo-camera', Icons.photo_camera_outlined, l.mediaTakePhoto, photosLeft),
            option('photo-gallery', Icons.photo_library_outlined, l.mediaChoosePhoto, photosLeft),
            if (camera)
              option('video-camera', Icons.videocam_outlined, l.mediaRecordVideo(MediaLimits.maxVideoSeconds), videosLeft),
            option('video-gallery', Icons.video_library_outlined, l.mediaChooseVideo, videosLeft),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;

    final type = choice.startsWith('video') ? MediaType.video : MediaType.image;
    final source = choice.endsWith('camera') ? ImageSource.camera : ImageSource.gallery;
    try {
      final XFile? file = type == MediaType.video
          ? await picker.pickVideo(source: source, maxDuration: const Duration(seconds: MediaLimits.maxVideoSeconds))
          : await picker.pickImage(
              source: source,
              maxWidth: MediaLimits.photoMaxSide,
              maxHeight: MediaLimits.photoMaxSide,
              imageQuality: MediaLimits.photoQuality,
            );
      if (file == null) return;
      final size = await file.length();
      if (!mounted) return;
      final rejection = checkMedia(type: type, bytes: size, current: _count(type));
      if (rejection != null) {
        showSnack(context, switch (rejection) {
          MediaRejection.tooBig => l.mediaTooBig(megabytes(size), MediaLimits.maxBytes(type) ~/ (1024 * 1024)),
          MediaRejection.tooMany =>
            type == MediaType.video ? l.mediaTooManyVideos(MediaLimits.maxVideos) : l.mediaTooManyPhotos(MediaLimits.maxPhotos),
        });
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pending.add(PendingMedia(bytes: bytes, type: type, contentType: mediaContentType(file.name)));
        _dirty = true;
      });
    } catch (_) {
      if (mounted) showSnack(context, l.mediaPickFailed);
    }
  }

  Future<void> _save() async {
    final l = context.l10n;
    if (_areas.isEmpty) {
      setState(() => _areasError = true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final mediaService = context.read<MediaService>();

    // Primero se suben los archivos nuevos; si algo falla, se borran los ya subidos.
    final uploaded = <MediaItem>[];
    try {
      for (final p in _pending) {
        uploaded.add(await mediaService.upload(widget.sessionId, p.bytes, type: p.type, contentType: p.contentType));
      }
    } catch (_) {
      await mediaService.removeAll(uploaded.map((m) => m.path));
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, l.mediaUploadFailed);
      }
      return;
    }
    if (!mounted) return;

    final report = SessionReport(
      sessionId: widget.sessionId,
      focusAreas: List.of(_areas),
      ratings: Map.of(_ratings),
      effort: _effort,
      drills: _drills.text,
      notes: _notes.text,
      nextGoals: _next.text,
      media: [..._media, ...uploaded],
    );
    try {
      final service = context.read<SessionService>();
      if (_editing) {
        await service.updateReport(report);
      } else {
        await service.complete(report);
      }
      // Los archivos quitados se borran solo cuando el registro ya no los usa.
      await mediaService.removeAll(_removed);
      if (!mounted) return;
      refreshSharedData(context);
      showSnack(context, _editing ? l.reportUpdated : l.reportSaved);
      Navigator.of(context).pop(true);
    } catch (e) {
      await mediaService.removeAll(uploaded.map((m) => m.path));
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt(context);
    final s = _session;
    if (s == null) {
      return FormLoadingScaffold(title: l.editReport, error: _loadError, onRetry: _load);
    }
    // Áreas guardadas que ya no están en el catálogo actual se conservan.
    final catalog = [for (final a in FocusArea.values) a.code, ..._areas.where((c) => FocusArea.tryParse(c) == null)];

    return UnsavedChangesGuard(
      dirty: _dirty && !_saving,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l.cancel,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(l.reportTitle(s.student?.fullName ?? '')),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              '${s.student?.fullName ?? ''} · ${fmt.dayShort(s.startAt)}, ${fmt.time(s.startAt)}',
              style: GoogleFonts.barlow(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 6),
            SectionHeader(l.focusAreasLabel),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final code in catalog)
                  FilterChip(
                    label: Text(areaLabel(l, code)),
                    selected: _areas.contains(code),
                    onSelected: (on) => _toggle(code, on),
                  ),
              ],
            ),
            if (_areasError)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l.errorFocusAreas,
                  style: GoogleFonts.barlow(color: AppColors.clay, fontWeight: FontWeight.w500),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _drills,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.drillsDoneLabel, alignLabelWithHint: true),
            ),
            SectionHeader(l.ratingsLabel, trailing: '1 · 5'),
            if (_areas.isEmpty)
              Text(l.ratingsHint, style: GoogleFonts.barlow(fontSize: 14, color: AppColors.muted))
            else
              for (final code in _areas) ...[
                RatingSelector(
                  label: areaLabel(l, code),
                  value: _ratings[code],
                  onChanged: (v) => setState(() {
                    _ratings[code] = v;
                    _dirty = true;
                  }),
                ),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 6),
            RatingSelector(
              label: l.effortGeneral,
              value: _effort,
              onChanged: (v) => setState(() {
                _effort = v;
                _dirty = true;
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.coachNotesLabel, alignLabelWithHint: true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _next,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.nextGoalsLabel,
                prefixIcon: const Icon(Icons.flag_outlined, color: AppColors.limeDeep),
              ),
            ),
            SectionHeader(l.mediaSection),
            MediaEditor(
              saved: _media,
              pending: _pending,
              onAdd: _addMedia,
              onRemoveSaved: (m) => setState(() {
                _media.remove(m);
                _removed.add(m.path);
                _dirty = true;
              }),
              onRemovePending: (p) => setState(() {
                _pending.remove(p);
                _dirty = true;
              }),
            ),
          ],
        ),
        bottomNavigationBar: BottomActionBar(
          children: [PrimaryButton(label: l.saveReport, loading: _saving, onPressed: _save)],
        ),
      ),
    );
  }
}
