import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../models/session_report.dart';
import '../services/media_service.dart';
import '../theme/app_colors.dart';
import '../utils/l10n.dart';
import '../utils/media_limits.dart';

/// Foto o vídeo elegido en el formulario que aún no se ha subido.
class PendingMedia {
  const PendingMedia({required this.bytes, required this.type, required this.contentType});

  final Uint8List bytes;
  final MediaType type;
  final String contentType;
}

const _thumbSize = 84.0;

/// Sección «Fotos y vídeos» del formulario A06: miniaturas con botón para quitar y una
/// casilla «Añadir» mientras no se llegue al límite.
class MediaEditor extends StatelessWidget {
  const MediaEditor({
    super.key,
    required this.saved,
    required this.pending,
    required this.onRemoveSaved,
    required this.onRemovePending,
    required this.onAdd,
  });

  final List<MediaItem> saved;
  final List<PendingMedia> pending;
  final ValueChanged<MediaItem> onRemoveSaved;
  final ValueChanged<PendingMedia> onRemovePending;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final total = saved.length + pending.length;
    final full = total >= MediaLimits.maxPhotos + MediaLimits.maxVideos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.mediaLimitsHint(
            MediaLimits.maxPhotos,
            MediaLimits.maxVideos,
            MediaLimits.maxVideoSeconds,
            MediaLimits.maxVideoBytes ~/ (1024 * 1024),
          ),
          style: GoogleFonts.barlow(fontSize: 13, color: AppColors.muted),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in saved)
              _Removable(
                tooltip: l.mediaRemove,
                onRemove: () => onRemoveSaved(m),
                child: m.isVideo ? const _VideoTile() : _RemotePhoto(path: m.path),
              ),
            for (final p in pending)
              _Removable(
                tooltip: l.mediaRemove,
                onRemove: () => onRemovePending(p),
                child: p.type == MediaType.video ? const _VideoTile() : _Thumb(child: Image.memory(p.bytes, fit: BoxFit.cover)),
              ),
            if (!full)
              Material(
                color: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onAdd,
                  child: SizedBox.square(
                    dimension: _thumbSize,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_a_photo_outlined, color: AppColors.green),
                        const SizedBox(height: 4),
                        Text(l.mediaAdd, style: GoogleFonts.barlow(fontSize: 13, color: AppColors.green)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Miniaturas del registro guardado (A05). Al tocarlas se abre la foto o el vídeo.
class MediaGallery extends StatelessWidget {
  const MediaGallery({super.key, required this.media});

  final List<MediaItem> media;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final m in media)
        GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (_) => m.isVideo ? VideoViewer(path: m.path) : PhotoViewer(path: m.path),
            ),
          ),
          child: m.isVideo ? const _VideoTile() : _RemotePhoto(path: m.path),
        ),
    ],
  );
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: SizedBox.square(dimension: _thumbSize, child: child),
  );
}

class _RemotePhoto extends StatelessWidget {
  const _RemotePhoto({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) => _Thumb(
    child: FutureBuilder<Uint8List>(
      future: context.read<MediaService>().load(path),
      builder: (context, snap) {
        if (snap.hasData) return Image.memory(snap.data!, fit: BoxFit.cover, gaplessPlayback: true);
        return ColoredBox(
          color: AppColors.limeSoft,
          child: Icon(snap.hasError ? Icons.broken_image_outlined : Icons.image_outlined, color: AppColors.green),
        );
      },
    ),
  );
}

class _VideoTile extends StatelessWidget {
  const _VideoTile();

  @override
  Widget build(BuildContext context) => _Thumb(
    child: ColoredBox(
      color: AppColors.green,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.play_circle_fill, color: AppColors.lime, size: 34),
          Text(context.l10n.mediaVideo, style: GoogleFonts.barlow(fontSize: 12, color: AppColors.white)),
        ],
      ),
    ),
  );
}

/// Quitar un archivo del formulario: botón redondo en la esquina de la miniatura.
class _Removable extends StatelessWidget {
  const _Removable({required this.child, required this.onRemove, required this.tooltip});

  final Widget child;
  final VoidCallback onRemove;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      Positioned(
        top: -8,
        right: -8,
        child: IconButton.filled(
          tooltip: tooltip,
          visualDensity: VisualDensity.compact,
          iconSize: 16,
          style: IconButton.styleFrom(backgroundColor: AppColors.graphite, foregroundColor: AppColors.white),
          onPressed: onRemove,
          icon: const Icon(Icons.close),
        ),
      ),
    ],
  );
}

/// Foto a pantalla completa, con zoom.
class PhotoViewer extends StatelessWidget {
  const PhotoViewer({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(backgroundColor: Colors.black, foregroundColor: AppColors.white),
    body: FutureBuilder<Uint8List>(
      future: context.read<MediaService>().load(path),
      builder: (context, snap) {
        if (snap.hasError) return _ViewerError();
        if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AppColors.lime));
        return InteractiveViewer(maxScale: 4, child: Center(child: Image.memory(snap.data!)));
      },
    ),
  );
}

/// Vídeo a pantalla completa. Se reproduce desde una dirección firmada (E25), sin
/// descargarlo entero. Tocar la imagen pausa o reanuda.
class VideoViewer extends StatefulWidget {
  const VideoViewer({super.key, required this.path});

  final String path;

  @override
  State<VideoViewer> createState() => _VideoViewerState();
}

class _VideoViewerState extends State<VideoViewer> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final url = await context.read<MediaService>().videoUrl(widget.path);
      final c = VideoPlayerController.networkUrl(url);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      await c.play();
      setState(() => _controller = c);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: AppColors.white),
      body: _failed
          ? _ViewerError()
          : c == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.lime))
          : GestureDetector(
              onTap: () => setState(() => c.value.isPlaying ? c.pause() : c.play()),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: AspectRatio(aspectRatio: c.value.aspectRatio, child: VideoPlayer(c)),
                    ),
                  ),
                  VideoProgressIndicator(
                    c,
                    allowScrubbing: true,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    colors: const VideoProgressColors(playedColor: AppColors.lime, bufferedColor: AppColors.muted),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ViewerError extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Text(context.l10n.mediaLoadFailed, style: GoogleFonts.barlow(color: AppColors.white)),
  );
}
