// Recorrido completo de la app contra el servidor local:
//   dart run tool/mock_supabase.dart --seed
//   flutter test integration_test/app_flow_test.dart -d <simulador>
// Cada `SHOT:` del registro marca un buen momento para una captura de pantalla.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:trazo/main.dart' as app;

Future<void> waitFor(WidgetTester t, Finder f, {int seconds = 15}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 150));
    if (f.evaluate().isNotEmpty) return;
  }
  throw TestFailure('No aparece: $f');
}

Future<void> settle(WidgetTester t, [int ms = 900]) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> shot(WidgetTester t, String name) async {
  await settle(t);
  // ignore: avoid_print
  print('SHOT:$name');
  await settle(t, 2500);
}

Future<void> typeInto(WidgetTester t, Finder f, String text) async {
  await t.tap(f);
  await settle(t, 400);
  await t.enterText(f, text);
  await settle(t, 300);
}

/// Botón atrás por tipo: `pageBack()` busca el tooltip en inglés y falla en español.
Future<void> goBack(WidgetTester t) async {
  await t.tap(find.byType(BackButton).hitTestable().first);
  await settle(t, 500);
}

Future<void> tapText(WidgetTester t, String text) async {
  final f = find.text(text).hitTestable();
  await waitFor(t, f);
  await t.tap(f.first);
  await settle(t, 500);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('recorrido principal en inglés y español', (t) async {
    app.main();
    final end = DateTime.now().add(const Duration(seconds: 20));
    while (find.byType(BottomNavigationBar).evaluate().isEmpty && find.text('Sign in').evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) throw TestFailure('La app no arranca');
      await t.pump(const Duration(milliseconds: 150));
    }
    await settle(t, 1500);

    // Partimos siempre de la pantalla de inicio de sesión.
    if (find.byType(BottomNavigationBar).evaluate().isNotEmpty) {
      await tapText(t, 'Profile');
      await tapText(t, 'Sign out');
      await tapText(t, 'Sign out');
      await waitFor(t, find.text('Sign in'));
    }

    // A01 · validación y error de credenciales
    await typeInto(t, find.byType(TextFormField).at(0), 'demo@trazo.app');
    await typeInto(t, find.byType(TextFormField).at(1), 'incorrecta');
    await tapText(t, 'Sign in');
    await waitFor(t, find.text('Incorrect email or password.'));
    await shot(t, '02_login_error');

    await typeInto(t, find.byType(TextFormField).at(1), 'trazo1234');
    await tapText(t, 'Sign in');
    await waitFor(t, find.text('Marta Soler'));
    await shot(t, '03_calendar_week');

    // A03 · vista de mes
    await tapText(t, 'Month');
    await shot(t, '04_calendar_month');
    await tapText(t, 'Week');

    // A05 · detalle con «La última vez»
    await tapText(t, 'Marta Soler');
    await waitFor(t, find.text('Last time'));
    await shot(t, '05_session_detail');

    // A06 · registrar el entrenamiento
    await tapText(t, 'Log training');
    await waitFor(t, find.text('Areas worked on'));
    await tapText(t, 'Save log');
    await waitFor(t, find.text('Choose at least one area'));
    await tapText(t, 'Backhand');
    await tapText(t, 'Footwork');
    await t.tap(find.bySemanticsLabel('Backhand: 4 out of 5'));
    await t.tap(find.bySemanticsLabel('Footwork: 4 out of 5'));
    await t.tap(find.bySemanticsLabel('Overall effort: 5 out of 5'));
    await settle(t, 300);
    final notes = find.widgetWithText(TextField, "Coach's notes");
    await t.scrollUntilVisible(notes, 200, scrollable: find.byType(Scrollable).first);
    await typeInto(t, notes, 'Better preparation; needs more net clearance.');
    final next = find.widgetWithText(TextField, 'For the next session');
    await t.scrollUntilVisible(next, 200, scrollable: find.byType(Scrollable).first);
    await typeInto(t, next, 'Height over the net');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await shot(t, '06_report_form');
    await tapText(t, 'Save log');
    await waitFor(t, find.text('Session log'));
    await shot(t, '07_session_completed');
    await goBack(t);
    await settle(t);

    // A04 · nueva sesión con alumno elegido en la hoja inferior
    await t.tap(find.byTooltip('New session'));
    await waitFor(t, find.text('Save session'));
    await tapText(t, 'Choose a student');
    await tapText(t, 'Joan Riba');
    await typeInto(t, find.byType(TextField).at(0), 'Court 4');
    await typeInto(t, find.byType(TextField).at(1), 'Grips and forehand');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await shot(t, '08_session_form');
    await tapText(t, 'Save session');
    await waitFor(t, find.text('Session created'));
    await shot(t, '09_calendar_after_create');

    // A07 · alumnos
    await tapText(t, 'Students');
    await waitFor(t, find.text('Laia Vidal'));
    await shot(t, '10_students');

    // A09 · ficha
    await tapText(t, 'Laia Vidal');
    await waitFor(t, find.text('History'));
    await shot(t, '11_student_detail');
    await goBack(t);
    await settle(t);

    // A08 · nuevo alumno
    await t.tap(find.byTooltip('Add student'));
    await waitFor(t, find.text('Save student'));
    await typeInto(t, find.byType(TextFormField).at(0), 'Oriol');
    await typeInto(t, find.byType(TextFormField).at(1), 'Mas');
    await tapText(t, 'Left-handed');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await shot(t, '12_student_form');
    await tapText(t, 'Save student');
    await waitFor(t, find.text('Oriol Mas'));

    // A10 · perfil y cambio de idioma
    await tapText(t, 'Profile');
    await waitFor(t, find.text('Carla Gil'));
    await shot(t, '13_profile_en');
    await tapText(t, 'Español');
    await waitFor(t, find.text('Idioma de la app'));
    await shot(t, '14_profile_es');
    await tapText(t, 'Calendario');
    await waitFor(t, find.text('Marta Soler'));
    await shot(t, '15_calendar_es');
    await tapText(t, 'Marta Soler');
    await waitFor(t, find.text('Registro de la sesión'));
    await shot(t, '16_session_completed_es');
    await goBack(t);
    await settle(t);
    await tapText(t, 'Alumnos');
    await tapText(t, 'Marta Soler');
    await waitFor(t, find.text('Historial'));
    await shot(t, '17_student_detail_es');

    // Deja la app en modo Automático para la próxima ejecución.
    await goBack(t);
    await settle(t);
    await tapText(t, 'Perfil');
    await tapText(t, 'Automático');
    await waitFor(t, find.text('App language'));
  });
}
