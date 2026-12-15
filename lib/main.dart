import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'config.dart';
import 'providers/auth_provider.dart';
import 'providers/calendar_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/reminder_provider.dart';
import 'providers/students_provider.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/coach_service.dart';
import 'services/media_service.dart';
import 'services/photo_service.dart';
import 'services/reminder_service.dart';
import 'services/session_service.dart';
import 'services/student_service.dart';
import 'services/token_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Las fuentes van incluidas en assets/google_fonts: la app funciona sin conexión.
  GoogleFonts.config.allowRuntimeFetching = false;
  await Future.wait([initializeDateFormatting('es'), initializeDateFormatting('en')]);
  final prefs = await SharedPreferences.getInstance();

  final auth = AuthService(
    baseUrl: AppConfig.supabaseUrl,
    anonKey: AppConfig.anonKey,
    storage: SecureTokenStorage(),
    timeout: AppConfig.requestTimeout,
  );
  final api = ApiClient(
    baseUrl: AppConfig.supabaseUrl,
    anonKey: AppConfig.anonKey,
    auth: auth,
    timeout: AppConfig.requestTimeout,
  );
  final sessions = SessionService(api);
  final students = StudentService(api);

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: sessions),
        Provider.value(value: students),
        Provider.value(value: CoachService(api)),
        Provider.value(value: PhotoService(api, auth)),
        Provider.value(value: MediaService(api, auth)),
        ChangeNotifierProvider(create: (_) => AuthProvider(auth)..init()),
        ChangeNotifierProvider(create: (_) => LocaleProvider(prefs)),
        ChangeNotifierProvider(create: (_) => CalendarProvider(sessions)),
        ChangeNotifierProvider(create: (_) => StudentsProvider(students)),
        ChangeNotifierProvider(create: (_) => ReminderProvider(prefs, sessions, LocalReminderScheduler())),
      ],
      child: const TrazoApp(),
    ),
  );
}
