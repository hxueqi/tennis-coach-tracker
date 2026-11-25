import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/session.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/l10n.dart';
import 'common.dart';

/// Tarjeta destacada «La última vez»: la única tarjeta oscura de la app.
class LastTimeCard extends StatelessWidget {
  const LastTimeCard({
    super.key,
    required this.session,
    this.title,
    this.nextLabel,
    this.showRatings = true,
    this.showNotes = true,
    this.onTap,
  });

  /// Sesión completada con su registro; `null` = estado vacío.
  final Session? session;
  final String? title;

  /// «Para hoy» en el detalle de sesión, «Para la próxima» en la ficha.
  final String? nextLabel;
  final bool showRatings;
  final bool showNotes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = session;
    final report = s?.report;

    final children = <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(title ?? l.lastTime, style: AppTheme.display(22, color: AppColors.lime)),
          ),
          if (s != null)
            Text(
              Fmt(context).dayShort(s.startAt),
              style: GoogleFonts.barlow(color: AppColors.white.withValues(alpha: .85), fontSize: 13),
            ),
        ],
      ),
    ];

    if (s == null || report == null) {
      children.add(
        Text(l.lastTimeEmpty, style: GoogleFonts.barlow(color: AppColors.white.withValues(alpha: .9), fontSize: 14)),
      );
    } else {
      children.add(
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final a in report.focusAreas) _Tag(areaLabel(l, a)),
            if (report.effort != null && !showRatings) _Tag(l.effortValue(report.effort!)),
          ],
        ),
      );
      if (showRatings) {
        for (final a in report.focusAreas) {
          final v = report.ratings[a];
          if (v == null) continue;
          children.add(_RatingRow(areaLabel(l, a), v));
        }
        if (report.effort != null) children.add(_RatingRow(l.effortLabel, report.effort!));
      }
      if (showNotes && (report.notes ?? '').isNotEmpty) {
        children.add(
          Text(
            report.notes!,
            style: GoogleFonts.barlow(color: AppColors.white.withValues(alpha: .92), fontSize: 14, height: 1.3),
          ),
        );
      }
      if ((report.nextGoals ?? '').isNotEmpty) {
        children.add(
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(11)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nextLabel ?? l.forNextTime,
                  style: GoogleFonts.barlow(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.greenDark),
                ),
                Text(
                  report.nextGoals!,
                  style: GoogleFonts.barlow(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.greenDark),
                ),
              ],
            ),
          ),
        );
      }
    }

    return Material(
      color: AppColors.green,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 9), children[i]],
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: AppColors.greenDark, borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: GoogleFonts.barlow(color: AppColors.white, fontSize: 13)),
  );
}

class _RatingRow extends StatelessWidget {
  const _RatingRow(this.label, this.value);
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(label, style: GoogleFonts.barlow(color: AppColors.white, fontSize: 14)),
      ),
      RatingBars(value, onDark: true),
    ],
  );
}
