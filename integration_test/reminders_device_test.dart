import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:trazo/services/reminder_service.dart';

/// Comprueba en un dispositivo o simulador real que los recordatorios se programan:
/// inicialización del plugin, zona horaria y aviso pendiente con su texto y su sesión.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('schedules and cancels a session reminder on the device', (tester) async {
    final scheduler = LocalReminderScheduler();
    expect(scheduler.supported, isTrue);
    await scheduler.init(onTap: (_) {});
    // Permiso «provisional» de iOS: se concede sin diálogo, así la prueba no necesita tocar la pantalla.
    // En la app, el permiso normal se pide al activar los recordatorios en el perfil.
    final granted = await FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(provisional: true, alert: true, sound: true);
    // ignore: avoid_print
    print('REMINDERS provisional granted=$granted');

    final at = DateTime.now().add(const Duration(minutes: 10));
    await scheduler.replaceAll([
      ReminderPlan(
        id: 0,
        at: at,
        title: 'Marta Soler · 09:00 en Pista 2',
        body: 'Para hoy: preparación temprana del revés',
        sessionId: 'session-1',
      ),
    ], channelName: 'Recordatorios de sesiones');

    final pending = await FlutterLocalNotificationsPlugin().pendingNotificationRequests();
    // ignore: avoid_print
    print('REMINDERS pending=${pending.map((p) => '${p.id}|${p.title}|${p.body}|${p.payload}').toList()}');
    expect(pending, hasLength(1));
    expect(pending.single.title, 'Marta Soler · 09:00 en Pista 2');
    expect(pending.single.payload, 'session-1');

    await scheduler.cancelAll();
    expect(await FlutterLocalNotificationsPlugin().pendingNotificationRequests(), isEmpty);
  });
}
