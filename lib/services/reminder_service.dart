import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../models/session.dart';

/// Un recordatorio ya preparado: cuándo sale, qué dice y qué sesión abre al tocarlo.
@immutable
class ReminderPlan {
  const ReminderPlan({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.sessionId,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;
  final String sessionId;
}

/// Días por delante que se programan. iOS admite como máximo 64 avisos pendientes.
const kReminderDays = 14;
const kMaxReminders = 60;

/// Prepara los recordatorios de las sesiones previstas: [lead] antes de cada una,
/// solo los que aún no han pasado. [lastGoals] trae, por alumno, las tareas
/// «Para la próxima» de su última sesión completada («La última vez»).
List<ReminderPlan> planReminders({
  required List<Session> sessions,
  required Map<String, String?> lastGoals,
  required Duration lead,
  required DateTime now,
  required AppLocalizations l,
}) {
  final upcoming = sessions.where((s) => s.isScheduled && s.startAt.subtract(lead).isAfter(now)).toList()
    ..sort((a, b) => a.startAt.compareTo(b.startAt));

  final time = DateFormat('HH:mm');
  final plans = <ReminderPlan>[];
  for (final s in upcoming.take(kMaxReminders)) {
    final name = s.student?.fullName ?? '';
    final place = (s.location ?? '').trim();
    final title = place.isEmpty
        ? l.reminderTitle(name, time.format(s.startAt))
        : l.reminderTitlePlace(name, time.format(s.startAt), place);

    final goal = (lastGoals[s.studentId] ?? '').trim();
    final planned = (s.plannedGoal ?? '').trim();
    final body = goal.isNotEmpty
        ? l.reminderBodyGoal(goal)
        : (planned.isNotEmpty ? l.reminderBodyPlanned(planned) : l.reminderBodyEmpty);

    plans.add(ReminderPlan(id: plans.length, at: s.startAt.subtract(lead), title: title, body: body, sessionId: s.id));
  }
  return plans;
}

/// Donde se programan los avisos. En las pruebas se sustituye por una versión en memoria.
abstract class ReminderScheduler {
  /// `false` en plataformas sin recordatorios (el navegador).
  bool get supported;

  Future<void> init({required void Function(String sessionId) onTap});

  /// Pide permiso al sistema. Devuelve si está concedido.
  Future<bool> requestPermission();

  /// Sustituye todos los avisos pendientes por [plans].
  Future<void> replaceAll(List<ReminderPlan> plans, {required String channelName});

  Future<void> cancelAll();

  /// Sesión del aviso que abrió la app, si la app se abrió tocando un recordatorio.
  Future<String?> launchSessionId();
}

/// Recordatorios locales con flutter_local_notifications (Android e iOS).
/// Los programa el propio teléfono: no hace falta servidor ni conexión.
class LocalReminderScheduler implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  Future<void>? _initializing;

  @override
  bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Se puede llamar varias veces: todas esperan a la misma inicialización.
  @override
  Future<void> init({required void Function(String sessionId) onTap}) {
    if (!supported) return Future.value();
    return _initializing ??= _init(onTap);
  }

  Future<void> _init(void Function(String sessionId) onTap) async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Europe/Madrid'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_trazo'),
        // El permiso se pide al activar los recordatorios en el perfil, no al abrir la app.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final id = r.payload;
        if (id != null && id.isNotEmpty) onTap(id);
      },
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (!supported) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> replaceAll(List<ReminderPlan> plans, {required String channelName}) async {
    if (!supported || !_ready) return;
    await _plugin.cancelAll();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'session_reminders',
        channelName,
        importance: Importance.high,
        priority: Priority.high,
        color: const Color(0xFF174C3C),
      ),
      iOS: const DarwinNotificationDetails(),
    );
    for (final p in plans) {
      await _plugin.zonedSchedule(
        id: p.id,
        scheduledDate: tz.TZDateTime.from(p.at, tz.local),
        notificationDetails: details,
        // Sin alarmas exactas: no requiere el permiso especial de Android 14.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: p.title,
        body: p.body,
        payload: p.sessionId,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!supported || !_ready) return;
    await _plugin.cancelAll();
  }

  @override
  Future<String?> launchSessionId() async {
    if (!supported || !_ready) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }
}
