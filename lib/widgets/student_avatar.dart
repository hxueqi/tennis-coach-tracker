import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../services/photo_service.dart';
import 'common.dart';

/// Foto del alumno o, si no tiene (o aún está cargando), sus iniciales.
class StudentAvatar extends StatelessWidget {
  const StudentAvatar({super.key, required this.student, this.size = 44, this.muted = false});

  final Student student;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final initials = InitialsAvatar(student.initials, size: size, muted: muted);
    final path = student.photoPath;
    if (path == null || path.isEmpty) return initials;
    return FutureBuilder<Uint8List>(
      future: context.read<PhotoService>().load(path),
      builder: (context, snap) {
        if (!snap.hasData) return initials;
        return PhotoCircle(bytes: snap.data!, size: size, muted: muted);
      },
    );
  }
}

/// Imagen recortada en círculo, del mismo tamaño que [InitialsAvatar].
class PhotoCircle extends StatelessWidget {
  const PhotoCircle({super.key, required this.bytes, required this.size, this.muted = false});

  final Uint8List bytes;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Opacity(
      opacity: muted ? .55 : 1,
      child: ClipOval(
        child: Image.memory(bytes, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true),
      ),
    ),
  );
}
