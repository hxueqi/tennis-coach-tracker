import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/coach.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/reminder_provider.dart';
import '../../services/coach_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/l10n.dart';
import '../../utils/ui.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';

enum _Lang { auto, es, en }

/// A10 · Perfil del entrenador, idioma de la app y cierre de sesión.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _club = TextEditingController();
  Coach? _coach;
  Object? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _phone, _club]) {
      c.addListener(() => setState(() {}));
    }
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _club.dispose();
    super.dispose();
  }

  /// E05.
  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final c = await context.read<CoachService>().get(context.read<AuthProvider>().userId);
      if (!mounted) return;
      setState(() {
        _coach = c;
        _name.text = c.fullName;
        _phone.text = c.phone ?? '';
        _club.text = c.club ?? '';
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  bool get _dirty {
    final c = _coach;
    if (c == null) return false;
    return _name.text.trim() != c.fullName ||
        _phone.text.trim() != (c.phone ?? '') ||
        _club.text.trim() != (c.club ?? '');
  }

  /// E06.
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l = context.l10n;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final saved = await context.read<CoachService>().update(
        Coach(id: _coach!.id, fullName: _name.text, phone: _phone.text, club: _club.text),
      );
      if (!mounted) return;
      setState(() => _coach = saved);
      showSnack(context, l.profileSaved);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// E04.
  Future<void> _logout() async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.confirmLogoutTitle,
      body: l.confirmLogoutBody,
      confirmLabel: l.logout,
      destructive: true,
    );
    if (ok && mounted) await context.read<AuthProvider>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final email = context.watch<AuthProvider>().email;
    final localeProvider = context.watch<LocaleProvider>();
    final lang = switch (localeProvider.locale?.languageCode) {
      'es' => _Lang.es,
      'en' => _Lang.en,
      _ => _Lang.auto,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle), toolbarHeight: 64),
      body: _coach == null && _error != null
          ? Center(
              child: ErrorView(error: _error!, onRetry: _load),
            )
          : _coach == null
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  Center(child: InitialsAvatar(initialsOf(_name.text.isEmpty ? email : _name.text), size: 84)),
                  const SizedBox(height: 8),
                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.barlow(fontSize: 15, color: AppColors.muted),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: l.fullNameLabel),
                    validator: (v) => Validators.required(l, v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: '${l.phoneLabel} (${l.optional})'),
                    validator: (v) => Validators.optionalPhone(l, v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _club,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(labelText: '${l.clubLabel} (${l.optional})'),
                  ),
                  const SizedBox(height: 18),
                  Text(l.languageLabel, style: AppTheme.display(20, color: AppColors.green)),
                  const SizedBox(height: 8),
                  SegmentedButton<_Lang>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: _Lang.auto, label: Text(l.languageAuto)),
                      ButtonSegment(value: _Lang.es, label: Text(l.languageEs)),
                      ButtonSegment(value: _Lang.en, label: Text(l.languageEn)),
                    ],
                    selected: {lang},
                    onSelectionChanged: (v) => localeProvider.setLocale(switch (v.first) {
                      _Lang.es => const Locale('es'),
                      _Lang.en => const Locale('en'),
                      _Lang.auto => null,
                    }),
                  ),
                  const SizedBox(height: 18),
                  const _RemindersSection(),
                  const SizedBox(height: 24),
                  PrimaryButton(label: l.saveChanges, loading: _saving, onPressed: _dirty ? _save : null),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(onPressed: _logout, icon: const Icon(Icons.logout), label: Text(l.logout)),
                ],
              ),
            ),
    );
  }
}

/// Recordatorios antes de cada sesión. Se guardan en el teléfono, como el idioma.
class _RemindersSection extends StatelessWidget {
  const _RemindersSection();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final reminders = context.watch<ReminderProvider>();
    final muted = GoogleFonts.barlow(fontSize: 13, color: AppColors.muted);

    Future<void> toggle(bool value) async {
      final ok = await reminders.setEnabled(value, l);
      if (!ok && context.mounted) showSnack(context, l.remindersDenied);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.remindersTitle, style: AppTheme.display(20, color: AppColors.green)),
        const SizedBox(height: 8),
        if (!reminders.supported)
          Text(l.remindersUnavailable, style: muted)
        else ...[
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              value: reminders.enabled,
              onChanged: toggle,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(l.remindersSwitch, style: GoogleFonts.barlow(fontSize: 16, fontWeight: FontWeight.w600)),
              subtitle: Text(l.remindersSwitchHint, style: muted),
            ),
          ),
          if (reminders.enabled) ...[
            FieldLabel(l.remindersLead),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final m in ReminderProvider.leadOptions)
                  ButtonSegment(value: m, label: Text(m == 60 ? l.oneHour : l.minutes(m))),
              ],
              selected: {reminders.leadMinutes},
              onSelectionChanged: (v) => reminders.setLead(v.first, l),
            ),
          ],
        ],
      ],
    );
  }
}
