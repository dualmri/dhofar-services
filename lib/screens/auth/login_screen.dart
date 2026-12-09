import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';

/// One screen for both "log in" and "create account".
/// When login succeeds, AuthGate (in app.dart) automatically shows Home,
/// because AuthProvider notifies its listeners.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _isLogin = true;
  bool _obscure = true;

  @override
  void dispose() {
    // Always dispose controllers to avoid memory leaks.
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final errorKey = _isLogin
        ? await auth.signIn(_emailCtrl.text, _passwordCtrl.text)
        : await auth.register(_emailCtrl.text, _passwordCtrl.text);
    if (errorKey != null && mounted) {
      _showMessage(context.tr(errorKey));
    }
  }

  Future<void> _forgotPassword() async {
    if (Validators.email(_emailCtrl.text) != null) {
      _showMessage(context.tr('errEmail'));
      return;
    }
    final errorKey =
        await context.read<AuthProvider>().sendPasswordReset(_emailCtrl.text);
    if (mounted) _showMessage(context.tr(errorKey ?? 'resetSent'));
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => context.read<LocaleProvider>().toggle(),
            child: Text(context.tr('language')),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.location_city,
                    size: 72, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 8),
                Text(
                  context.tr('appTitle'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(
                    labelText: context.tr('email'),
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: (v) => _tr(Validators.email(v)),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: context.tr('password'),
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                          _obscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => _tr(Validators.password(v)),
                ),
                if (!_isLogin) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: context.tr('confirmPassword'),
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    validator: (v) => v != _passwordCtrl.text
                        ? context.tr('errPasswordMatch')
                        : null,
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isLoading ? null : _submit,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.tr(_isLogin ? 'login' : 'register')),
                  ),
                ),
                if (_isLogin)
                  TextButton(
                    onPressed: isLoading ? null : _forgotPassword,
                    child: Text(context.tr('forgotPassword')),
                  ),
                TextButton(
                  onPressed: () => setState(() => _isLogin = !_isLogin),
                  child:
                      Text(context.tr(_isLogin ? 'noAccount' : 'haveAccount')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _tr(String? key) => key == null ? null : context.tr(key);
}
