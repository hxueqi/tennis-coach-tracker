import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../config.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/l10n.dart';
import '../../utils/ui.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';
import '../../widgets/trazo_logo.dart';
import 'register_screen.dart';

/// A01 · Inicio de sesión.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().signIn(_email.text, _password.text);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: AutofillGroup(
                  onDisposeAction: AutofillContextAction.cancel,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: TrazoSymbol(size: 76)),
                      const SizedBox(height: 18),
                      const Center(child: TrazoWordmark(height: 40)),
                      const SizedBox(height: 10),
                      Text(
                        l.tagline,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.barlow(fontSize: 16, color: AppColors.muted),
                      ),
                      const SizedBox(height: 36),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: InputDecoration(labelText: l.emailLabel),
                        validator: (v) => Validators.email(l, v),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscure,
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: l.passwordLabel,
                          suffixIcon: IconButton(
                            tooltip: _obscure ? l.showPassword : l.hidePassword,
                            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => Validators.required(l, v),
                      ),
                      const SizedBox(height: 22),
                      PrimaryButton(label: l.loginButton, loading: _loading, onPressed: _submit),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(l.noAccount, style: GoogleFonts.barlow(fontSize: 15, color: AppColors.muted)),
                          TextButton(
                            onPressed: _loading
                                ? null
                                : () =>
                                      Navigator.of(context)
                                          .push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                            child: Text(l.createAccountLink),
                          ),
                        ],
                      ),
                      if (kDebugMode && AppConfig.usesLocalServer)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Servidor local · ${AppConfig.supabaseUrl}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.barlow(fontSize: 12, color: AppColors.muted),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
