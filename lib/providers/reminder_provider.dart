import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../services/reminder_service.dart';
import '../services/session_service.dart';

/// Ajustes de los recordatorios (A10) y sincronización con las sesiones previstas.
/// Como el idioma, los ajustes se guardan en el teléfono.
class ReminderProvider extends ChangeNotifier {
  ReminderProvider(this._prefs, this._sessions, this._scheduler)
    : _enabled = _prefs.getBool(_enabledKey) ?? false,
      _leadMinutes = _prefs.getInt(_leadKey) ?? 30;

  static const leadOptions = [15, 30, 60];
  static const _enabledKey = 'trazo.reminders.enabled';
  static const _leadKey = 'trazo.reminders.lead';

  final SharedPreferences _prefs;
  final SessionService _sessions;
  final ReminderScheduler _scheduler;

  bool _enabled;
  int _leadMinutes;
  Future<void>? _running;
  AppLocalizations? _pending;

  bool get supported => _scheduler.supported;
  bool get enabled => _enabled && supported;
  int get leadMinutes => _leadMinutes;

  Future<void> init({required void Function(String sessionId) onTap}) => _scheduler.init(onTap: onTap);

  Future<String?> launchSessionId() => _scheduler.launchSessionId();

  /// Activa o desactiva los avisos. Al activarlos pide permiso; devuelve `false` si se deniega.
  Future<bool> setEnabled(bool value, AppLocalizations l) async {
    if (value && !await _scheduler.requestPermission()) return false;
    _enabled = value;
    notifyListeners();
    await _prefs.setBool(_enabledKey, value);
    await sync(l);
    return true;
  }

  Future<void> setLead(int minutes, AppLocalizations l) async {
    _leadMinutes = minutes;
    notifyListeners();
    await _prefs.setInt(_leadKey, minutes);
    await sync(l);
  }

  /// Vuelve a programar los avisos de los próximos [kReminderDays] días.
  /// Se llama al entrar, tras cada cambio de sesiones, al cambiar ajustes o idioma.
  /// Si ya hay una sincronización en marcha, se repite al acabar con los datos nuevos.
  Future<void> sync(AppLocalizations l) async {
    if (!supported) return;
    _pending = l;
    if (_running != null) return _running;
    _running = () async {
      try {
        while (_pending != null) {
          final next = _pending!;
          _pending = null;
          await _syncOnce(next);
        }
      } finally {
        _running = null;
      }
    }();
    return _running;
  }

  Future<void> _syncOnce(AppLocalizations l) async {
    if (!enabled) {
      await _scheduler.cancelAll();
      return;
    }
    try {
      final now = DateTime.now();
      // E11: sesiones de los próximos días.
      final sessions = await _sessions.inRange(now, now.add(const Duration(days: kReminderDays)));
      final scheduled = sessions.where((s) => s.isScheduled).toList();

      // E13 con limit=1 por alumno: «La última vez», para el texto del aviso.
      final goals = <String, String?>{};
      for (final id in scheduled.map((s) => s.studentId).toSet()) {
        final last = await _sessions.history(id, limit: 1);
        goals[id] = last.isEmpty ? null : last.first.report?.nextGoals;
      }

      final plans = planReminders(
        sessions: scheduled,
        lastGoals: goals,
        lead: Duration(minutes: _leadMinutes),
        now: now,
        l: l,
      );
      await _scheduler.replaceAll(plans, channelName: l.reminderChannel);
    } catch (e) {
      // Sin conexión se conservan los avisos ya programados.
      debugPrint('Recordatorios: no se han podido actualizar ($e)');
    }
  }

  /// Al cerrar sesión no deben quedar avisos de la cuenta anterior.
  Future<void> clear() => _scheduler.cancelAll();
}
