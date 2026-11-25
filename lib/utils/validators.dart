import '../l10n/app_localizations.dart';

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
final _phone = RegExp(r'^\+?[0-9 ()-]{6,20}$');

abstract final class Validators {
  static String? required(AppLocalizations l, String? v) => (v == null || v.trim().isEmpty) ? l.errorRequired : null;

  static String? email(AppLocalizations l, String? v) {
    if (v == null || v.trim().isEmpty) return l.errorRequired;
    return _email.hasMatch(v.trim()) ? null : l.errorEmail;
  }

  static String? optionalEmail(AppLocalizations l, String? v) => (v == null || v.trim().isEmpty) ? null : email(l, v);

  static String? optionalPhone(AppLocalizations l, String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return _phone.hasMatch(v.trim()) ? null : l.errorPhone;
  }

  static String? password(AppLocalizations l, String? v) {
    if (v == null || v.isEmpty) return l.errorRequired;
    return v.length < 8 ? l.errorPasswordShort : null;
  }
}
