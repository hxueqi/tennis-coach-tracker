import 'package:flutter/foundation.dart';

/// Conexión con Supabase.
///
/// Se configura al compilar:
/// ```
/// flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///             --dart-define=SUPABASE_ANON_KEY=eyJ...
/// ```
/// Sin valores, la app usa el servidor local de desarrollo (`tool/mock_supabase.dart`).
abstract final class AppConfig {
  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get usesLocalServer => _url.isEmpty;

  static String get supabaseUrl {
    if (_url.isNotEmpty) return _url.endsWith('/') ? _url.substring(0, _url.length - 1) : _url;
    // El emulador de Android llega al ordenador a través de 10.0.2.2.
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final host = android ? '10.0.2.2' : '127.0.0.1';
    return 'http://$host:54321';
  }

  static String get anonKey => _anonKey.isNotEmpty ? _anonKey : 'local-dev-anon-key';

  static const requestTimeout = Duration(seconds: 15);
}
