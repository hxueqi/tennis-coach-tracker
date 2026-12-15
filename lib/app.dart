import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/calendar_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/reminder_provider.dart';
import 'providers/students_provider.dart';
import 'services/media_service.dart';
import 'services/photo_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_shell.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'utils/ui.dart';
import 'widgets/common.dart';
import 'widgets/trazo_logo.dart';

/// Navegador principal: permite abrir una sesión al tocar un recordatorio.
final appNavigatorKey = GlobalKey<NavigatorState>();

class TrazoApp extends StatelessWidget {
  const TrazoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    return MaterialApp(
      title: 'Trazo',
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: LocaleProvider.supported,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeListResolutionCallback: (device, _) => locale ?? LocaleProvider.resolve(device),
      // Tocar fuera de un campo de texto cierra el teclado en todas las pantallas.
      builder: (context, child) => DismissKeyboard(child: child!),
      home: const AuthGate(),
    );
  }
}

/// Decide entre inicio de sesión (A01) y la app (A03) según la sesión guardada.
/// Al entrar o salir se vacía la pila de navegación.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  AuthStatus? _last;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = Provider.of<AuthProvider>(context);
    if (_last != null && _last != auth.status) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).popUntil((r) => r.isFirst);
        if (auth.status == AuthStatus.unauthenticated) {
          context.read<CalendarProvider>().reset();
          context.read<StudentsProvider>().reset();
          context.read<ReminderProvider>().clear();
          context.read<PhotoService>().clear();
          context.read<MediaService>().clear();
          if (auth.consumeExpired()) showSnack(context, AppLocalizations.of(context).errorSessionExpired);
        }
      });
    }
    _last = auth.status;
  }

  @override
  Widget build(BuildContext context) => switch (context.watch<AuthProvider>().status) {
    AuthStatus.unknown => const _Splash(),
    AuthStatus.authenticated => const HomeShell(),
    AuthStatus.unauthenticated => const LoginScreen(),
  };
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppColors.green,
    body: Center(
      child: TrazoSymbol(size: 96, color: AppColors.ivory, dotColor: AppColors.lime),
    ),
  );
}
