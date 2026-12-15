import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:trazo/l10n/app_localizations.dart';
import 'package:trazo/models/session.dart';
import 'package:trazo/models/session_report.dart';
import 'package:trazo/providers/auth_provider.dart';
import 'package:trazo/screens/auth/login_screen.dart';
import 'package:trazo/services/auth_service.dart';
import 'package:trazo/services/token_storage.dart';
import 'package:trazo/theme/app_theme.dart';
import 'package:trazo/widgets/common.dart';
import 'package:trazo/widgets/last_time_card.dart';

Widget wrap(Widget child, {Locale locale = const Locale('es')}) => MaterialApp(
  theme: AppTheme.light(),
  locale: locale,
  supportedLocales: const [Locale('es'), Locale('en')],
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  builder: (context, child) => DismissKeyboard(child: child!),
  home: child,
);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('es');
    await initializeDateFormatting('en');
  });

  testWidgets('A01 valida los campos antes de llamar al servidor', (tester) async {
    final auth = AuthService(baseUrl: 'http://localhost', anonKey: 'k', storage: MemoryTokenStorage());
    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => AuthProvider(auth), child: wrap(const LoginScreen())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Campo obligatorio'), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).first, 'no-es-correo');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Introduce un correo válido'), findsOneWidget);
  });

  testWidgets('Tocar fuera de un campo cierra el teclado', (tester) async {
    final auth = AuthService(baseUrl: 'http://localhost', anonKey: 'k', storage: MemoryTokenStorage());
    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => AuthProvider(auth), child: wrap(const LoginScreen())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextFormField).first);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tapAt(const Offset(20, 20)); // zona vacía de la pantalla
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(FocusManager.instance.primaryFocus?.context?.widget, isNot(isA<EditableText>()));
  });

  testWidgets('A01 se muestra en inglés', (tester) async {
    final auth = AuthService(baseUrl: 'http://localhost', anonKey: 'k', storage: MemoryTokenStorage());
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(auth),
        child: wrap(const LoginScreen(), locale: const Locale('en')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Trace every student\'s progress'), findsOneWidget);
  });

  testWidgets('RatingSelector devuelve el valor tocado', (tester) async {
    int? value;
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) =>
                RatingSelector(label: 'Revés', value: value, onChanged: (v) => setState(() => value = v)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('4'));
    await tester.pump();
    expect(value, 4);
    // Zona táctil de al menos 48 dp.
    expect(tester.getSize(find.ancestor(of: find.text('4'), matching: find.byType(InkWell))).height, 48);
  });

  testWidgets('«La última vez» traduce las áreas y muestra la tarea', (tester) async {
    final s = Session(
      id: 'x',
      studentId: 's',
      startAt: DateTime(2026, 11, 5, 9),
      endAt: DateTime(2026, 11, 5, 10),
      report: const SessionReport(
        sessionId: 'x',
        focusAreas: ['backhand', 'footwork'],
        ratings: {'backhand': 3},
        nextGoals: 'Preparación temprana',
      ),
    );
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: LastTimeCard(session: s, nextLabel: 'Para hoy'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('La última vez'), findsOneWidget);
    expect(find.text('Revés'), findsWidgets);
    expect(find.text('Juego de pies'), findsOneWidget);
    expect(find.text('Preparación temprana'), findsOneWidget);
    expect(find.text('Jue 5 nov'), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        Scaffold(body: LastTimeCard(session: s)),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Last time'), findsOneWidget);
    expect(find.text('Footwork'), findsOneWidget);
    expect(find.text('Thu 5 Nov'), findsOneWidget);
  });

  testWidgets('«La última vez» vacía en la primera sesión', (tester) async {
    await tester.pumpWidget(wrap(const Scaffold(body: LastTimeCard(session: null))));
    await tester.pumpAndSettle();
    expect(find.textContaining('primera sesión'), findsOneWidget);
  });
}
