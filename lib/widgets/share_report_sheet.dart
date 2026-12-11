import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../models/session.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/l10n.dart';
import '../utils/report_message.dart';
import '../utils/ui.dart';

/// A05 · «Enviar resumen al alumno»: el registro de la sesión como mensaje editable,
/// que se copia o se envía con la hoja de compartir del sistema (WhatsApp, correo…).
class ShareReportSheet extends StatefulWidget {
  const ShareReportSheet({super.key, required this.session});

  final Session session;

  static Future<void> show(BuildContext context, Session session) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ShareReportSheet(session: session),
  );

  @override
  State<ShareReportSheet> createState() => _ShareReportSheetState();
}

class _ShareReportSheetState extends State<ShareReportSheet> {
  TextEditingController? _text;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _text ??= TextEditingController(
      text: reportMessage(l: context.l10n, fmt: Fmt(context), session: widget.session),
    );
  }

  @override
  void dispose() {
    _text?.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _share(BuildContext buttonContext) async {
    final box = buttonContext.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: _text!.text,
        subject: context.l10n.shareReportSubject,
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = widget.session.student?.firstName ?? '';
    final media = MediaQuery.of(context);
    // Con el teclado abierto el texto se encoge para que los botones sigan a la vista.
    final fieldMax = (media.size.height - media.viewInsets.bottom - media.padding.top - 300).clamp(
      120.0,
      media.size.height * .45,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l.shareReportTitle(name), style: AppTheme.display(26, color: AppColors.green)),
                  ),
                  // Cierra el teclado al terminar de editar.
                  if (_focus.hasFocus) TextButton(onPressed: _focus.unfocus, child: Text(l.shareDoneEditing)),
                ],
              ),
              const SizedBox(height: 4),
              Text(l.shareReportHint, style: GoogleFonts.barlow(fontSize: 14, color: AppColors.muted)),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: fieldMax),
                child: TextField(
                  controller: _text,
                  focusNode: _focus,
                  onTapOutside: (_) => _focus.unfocus(),
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  style: GoogleFonts.barlow(fontSize: 15, height: 1.4, color: AppColors.graphite),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: _text!.text));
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
                        onPressed: () => _share(buttonContext),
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
      ),
    );
  }
}
