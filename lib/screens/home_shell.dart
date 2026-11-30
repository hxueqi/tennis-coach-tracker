import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../providers/reminder_provider.dart';

import '../utils/l10n.dart';
import 'calendar/calendar_screen.dart';
import 'profile/profile_screen.dart';
import 'sessions/session_detail_screen.dart';
import 'students/students_screen.dart';

/// Pestañas principales: Calendario (A03), Alumnos (A07) y Perfil (A10).
/// `IndexedStack` conserva el estado de cada pestaña al cambiar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _visited = <int>{0};
  Locale? _syncedLocale;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startReminders());
  }

  /// Prepara los recordatorios y, si la app se abrió tocando uno, muestra su sesión.
  Future<void> _startReminders() async {
    final reminders = context.read<ReminderProvider>();
    await reminders.init(onTap: _openSession);
    final launched = await reminders.launchSessionId();
    if (launched != null) _openSession(launched);
  }

  void _openSession(String id) {
    appNavigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => SessionDetailScreen(sessionId: id)));
  }

  /// Al entrar y al cambiar de idioma se vuelven a programar los avisos (su texto depende del idioma).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (locale != _syncedLocale) {
      _syncedLocale = locale;
      final reminders = context.read<ReminderProvider>();
      final l = context.l10n;
      reminders.init(onTap: _openSession).then((_) => reminders.sync(l));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const CalendarScreen(),
          _visited.contains(1) ? const StudentsScreen() : const SizedBox.shrink(),
          _visited.contains(2) ? const ProfileScreen() : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() {
          _index = i;
          _visited.add(i);
        }),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_month_outlined),
            activeIcon: const Icon(Icons.calendar_month),
            label: l.navCalendar,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.groups_outlined),
            activeIcon: const Icon(Icons.groups),
            label: l.navStudents,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l.navProfile,
          ),
        ],
      ),
    );
  }
}
