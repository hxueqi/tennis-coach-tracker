import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/codes.dart';
import '../services/api_exception.dart';

export '../l10n/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get localeTag => Localizations.localeOf(this).languageCode;
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Fechas y horas según el idioma. Formato de 24 h en ambos idiomas.
class Fmt {
  Fmt(BuildContext context) : _l = context.localeTag;

  /// Sin contexto, p. ej. en funciones puras y pruebas.
  const Fmt.of(this._l);

  final String _l;

  bool get _es => _l == 'es';

  /// «Martes 10 de noviembre» / «Tuesday 10 November».
  String dayLong(DateTime d) => _cap(DateFormat(_es ? "EEEE d 'de' MMMM" : 'EEEE d MMMM', _l).format(d));

  /// «Jue 5 nov» / «Thu 5 Nov».
  String dayShort(DateTime d) => _cap(DateFormat('EEE d MMM', _l).format(d).replaceAll('.', ''));

  /// «5 nov» / «5 Nov».
  String dayMonth(DateTime d) => DateFormat('d MMM', _l).format(d).replaceAll('.', '');

  String monthName(DateTime d) => _cap(DateFormat('MMMM', _l).format(d));

  String time(DateTime d) => DateFormat('HH:mm', _l).format(d);

  String timeRange(DateTime a, DateTime b) => '${time(a)}–${time(b)}';

  String numericDate(DateTime d) => DateFormat('dd/MM/yyyy', _l).format(d);
}

extension SessionStatusL10n on SessionStatus {
  String label(AppLocalizations l) => switch (this) {
    SessionStatus.scheduled => l.statusScheduled,
    SessionStatus.completed => l.statusCompleted,
    SessionStatus.cancelled => l.statusCancelled,
    SessionStatus.noShow => l.statusNoShow,
  };
}

extension LevelL10n on StudentLevel {
  String label(AppLocalizations l) => switch (this) {
    StudentLevel.beginner => l.levelBeginner,
    StudentLevel.intermediate => l.levelIntermediate,
    StudentLevel.advanced => l.levelAdvanced,
    StudentLevel.competition => l.levelCompetition,
  };
}

extension HandL10n on DominantHand {
  String label(AppLocalizations l) => this == DominantHand.right ? l.handRight : l.handLeft;
}

extension BackhandL10n on BackhandType {
  String label(AppLocalizations l) => this == BackhandType.oneHanded ? l.backhandOne : l.backhandTwo;
  String longLabel(AppLocalizations l) => this == BackhandType.oneHanded ? l.backhandOneLong : l.backhandTwoLong;
}

extension FocusAreaL10n on FocusArea {
  String label(AppLocalizations l) => switch (this) {
    FocusArea.forehand => l.areaForehand,
    FocusArea.backhand => l.areaBackhand,
    FocusArea.serve => l.areaServe,
    FocusArea.volley => l.areaVolley,
    FocusArea.returnOfServe => l.areaReturn,
    FocusArea.footwork => l.areaFootwork,
    FocusArea.tactics => l.areaTactics,
    FocusArea.fitness => l.areaFitness,
  };
}

/// Traduce un código de área guardado; los desconocidos se muestran tal cual.
String areaLabel(AppLocalizations l, String code) => FocusArea.tryParse(code)?.label(l) ?? code;

String errorMessage(AppLocalizations l, Object error) {
  if (error is! ApiException) return l.errorGeneric;
  return switch (error.type) {
    ApiErrorType.network => l.errorNetwork,
    ApiErrorType.sessionExpired => l.errorSessionExpired,
    ApiErrorType.invalidCredentials => l.errorInvalidCredentials,
    ApiErrorType.emailNotConfirmed => l.errorEmailNotConfirmed,
    ApiErrorType.emailTaken => l.errorEmailTaken,
    ApiErrorType.weakPassword => l.errorWeakPassword,
    ApiErrorType.overlap => l.overlapBody,
    ApiErrorType.sessionNotAvailable => l.errorSessionNotAvailable,
    ApiErrorType.notFound || ApiErrorType.server => l.errorGeneric,
  };
}
