import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/session_report.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/l10n.dart';
import 'common.dart';
import 'session_media.dart';

/// Resumen del registro de una sesión completada (A05).
/// Tarjeta clara: la única tarjeta oscura es «La última vez».
class ReportSummaryCard extends StatelessWidget {
  const ReportSummaryCard({super.key, required this.report});

  final SessionReport report;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = report;
    final label = GoogleFonts.barlow(fontSize: 13, color: AppColors.muted);
    final body = GoogleFonts.barlow(fontSize: 15, height: 1.3);

    Widget block(String title, String text) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: label),
        const SizedBox(height: 2),
        Text(text, style: body),
      ],
    );

    Widget ratingRow(String name, int value) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(child: Text(name, style: GoogleFonts.barlow(fontSize: 14))),
          RatingBars(value),
        ],
      ),
    );

    final children = <Widget>[
      Text(l.reportSection, style: AppTheme.display(22, color: AppColors.green)),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final a in r.focusAreas)
            Pill(areaLabel(l, a), background: AppColors.limeSoft, foreground: AppColors.green),
        ],
      ),
      if (r.ratings.isNotEmpty || r.effort != null)
        Column(
          children: [
            for (final a in r.focusAreas)
              if (r.ratings[a] != null) ratingRow(areaLabel(l, a), r.ratings[a]!),
            if (r.effort != null) ratingRow(l.effortLabel, r.effort!),
          ],
        ),
      if ((r.drills ?? '').isNotEmpty) block(l.drillsLabel, r.drills!),
      if ((r.notes ?? '').isNotEmpty) block(l.notesLabel, r.notes!),
      if ((r.nextGoals ?? '').isNotEmpty) block(l.forNextTime, r.nextGoals!),
      if (r.media.isNotEmpty) ...[Text(l.mediaSection, style: label), MediaGallery(media: r.media)],
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 10), children[i]],
        ],
      ),
    );
  }
}
