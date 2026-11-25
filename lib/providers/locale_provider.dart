import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Idioma de la interfaz. `null` = Automático (idioma del teléfono).
class LocaleProvider extends ChangeNotifier {
  LocaleProvider(this._prefs) : _locale = _parse(_prefs.getString(_key));

  static const supported = [Locale('es'), Locale('en')];
  static const _key = 'trazo.locale';

  final SharedPreferences _prefs;
  Locale? _locale;

  Locale? get locale => _locale;

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    notifyListeners();
    if (locale == null) {
      await _prefs.remove(_key);
    } else {
      await _prefs.setString(_key, locale.languageCode);
    }
  }

  /// Si el idioma del teléfono no es español ni inglés, se usa español.
  static Locale resolve(List<Locale>? device) {
    for (final l in device ?? const <Locale>[]) {
      for (final s in supported) {
        if (s.languageCode == l.languageCode) return s;
      }
    }
    return supported.first;
  }

  static Locale? _parse(String? code) => switch (code) {
    'es' => const Locale('es'),
    'en' => const Locale('en'),
    _ => null,
  };
}
