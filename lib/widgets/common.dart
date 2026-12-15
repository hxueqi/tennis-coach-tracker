import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/codes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/l10n.dart';

/// Cierra el teclado al tocar fuera de un campo de texto. Envuelve toda la app.
class DismissKeyboard extends StatelessWidget {
  const DismissKeyboard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    child: child,
  );
}

/// Círculo lima con las iniciales del alumno o del entrenador.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.initials, {super.key, this.size = 44, this.muted = false});

  final String initials;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: muted ? AppColors.border : AppColors.lime, shape: BoxShape.circle),
      child: Text(initials, style: AppTheme.display(size * 0.4, color: AppColors.greenDark)),
    ),
  );
}

/// Etiqueta de estado de una sesión.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.onDark = false});

  final SessionStatus status;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      SessionStatus.scheduled => onDark ? (AppColors.lime, AppColors.greenDark) : (AppColors.limeSoft, AppColors.green),
      SessionStatus.completed => (AppColors.green, AppColors.white),
      SessionStatus.cancelled => (AppColors.claySoft, const Color(0xFF8E3D1C)),
      SessionStatus.noShow => (AppColors.border, AppColors.graphite),
    };
    return Pill(
      status.label(context.l10n),
      background: onDark && status == SessionStatus.completed ? AppColors.greenDark : bg,
      foreground: fg,
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, required this.background, required this.foreground});

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(9)),
    child: Text(
      text,
      style: GoogleFonts.barlow(fontSize: 12, fontWeight: FontWeight.w600, color: foreground),
    ),
  );
}

/// Cinco barras de valoración (solo lectura).
class RatingBars extends StatelessWidget {
  const RatingBars(this.value, {super.key, this.onDark = false});

  final int value;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$value/5',
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            Container(
              width: 16,
              height: 6,
              margin: EdgeInsets.only(left: i == 0 ? 0 : 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: i < value
                    ? (onDark ? AppColors.lime : AppColors.green)
                    : (onDark ? AppColors.ratingOff : AppColors.border),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Selector de 1 a 5 con zonas táctiles de 48 dp.
class RatingSelector extends StatelessWidget {
  const RatingSelector({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: GoogleFonts.barlow(fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Row(
        children: [
          for (var v = 1; v <= 5; v++) ...[
            if (v > 1) const SizedBox(width: 6),
            Expanded(
              child: Semantics(
                button: true,
                selected: value == v,
                label: context.l10n.ratingOf(label, v),
                child: ExcludeSemantics(
                  child: Material(
                    color: value == v ? AppColors.lime : AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                      side: BorderSide(color: value == v ? AppColors.lime : AppColors.border),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => onChanged(v),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: Text(
                            '$v',
                            style: GoogleFonts.barlow(
                              fontSize: 16,
                              fontWeight: value == v ? FontWeight.w700 : FontWeight.w500,
                              color: value == v ? AppColors.greenDark : AppColors.graphite,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ],
  );
}

/// Tarjeta blanca básica.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Título de sección: «Historial · 18 sesiones».
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(title, style: AppTheme.display(20, color: AppColors.green)),
        ),
        if (trailing != null) Text(trailing!, style: GoogleFonts.barlow(fontSize: 13, color: AppColors.muted)),
      ],
    ),
  );
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 8),
    child: Text(
      text,
      style: GoogleFonts.barlow(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.green),
    ),
  );
}

/// Estado vacío con icono, texto y acción opcional.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.hint, this.action});

  final IconData icon;
  final String title;
  final String? hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 40, color: AppColors.limeDeep),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTheme.display(20, color: AppColors.green),
        ),
        if (hint != null) ...[
          const SizedBox(height: 4),
          Text(
            hint!,
            textAlign: TextAlign.center,
            style: GoogleFonts.barlow(color: AppColors.muted, fontSize: 15),
          ),
        ],
        if (action != null) ...[const SizedBox(height: 14), action!],
      ],
    ),
  );
}

/// Error de red con botón de reintento.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.wifi_off_rounded,
    title: errorMessage(context.l10n, error),
    action: OutlinedButton(
      style: OutlinedButton.styleFrom(minimumSize: const Size(160, 48)),
      onPressed: onRetry,
      child: Text(context.l10n.retry),
    ),
  );
}

/// Botón principal con indicador de carga.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.accent = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  /// Lima sobre pantallas con cabecera verde.
  final bool accent;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: accent
        ? FilledButton.styleFrom(backgroundColor: AppColors.lime, foregroundColor: AppColors.greenDark)
        : null,
    onPressed: loading ? null : onPressed,
    child: loading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.green),
          )
        : Text(label),
  );
}

/// Zona inferior fija para el botón principal de una pantalla.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 8), children[i]],
        ],
      ),
    ),
  );
}

/// Formulario en modo edición mientras carga sus datos del servidor (A04, A06, A08).
class FormLoadingScaffold extends StatelessWidget {
  const FormLoadingScaffold({super.key, required this.title, this.error, required this.onRetry});

  final String title;
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: context.l10n.cancel,
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: Text(title),
    ),
    body: Center(
      child: error != null ? ErrorView(error: error!, onRetry: onRetry) : const CircularProgressIndicator(),
    ),
  );
}
