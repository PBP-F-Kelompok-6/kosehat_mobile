import 'package:flutter/material.dart';
import 'package:kosehat_mobile/screens/menu.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';
import 'package:kosehat_mobile/screens/registration_page.dart';
import 'package:kosehat_mobile/services/auth_api.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final auth = AuthApi(context.read<CookieRequest>());
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await auth.login(_username.text.trim(), _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const MyHomePage()),
      );
    } on AuthApiException catch (error) {
      _showError(error.message);
    } on FormatException {
      _showError('Layanan login belum mengembalikan respons JSON yang valid.');
    } on Exception {
      _showError('Tidak dapat terhubung ke layanan login. Coba lagi.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _error = message;
    });
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: RecipeColors.olive),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: RecipeColors.olive, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RecipeColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: RecipeColors.yellow,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.eco_outlined,
                            size: 30,
                            color: RecipeColors.olive,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'KoSehat Mobile',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: RecipeColors.olive,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'LIVE HEALTHY, LIVE GREEN',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: RecipeColors.accent,
                        ),
                      ),
                      const SizedBox(height: 24),
                      RecipePanel(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Masuk ke KoSehat',
                              style: RecipeText.heading,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Kelola pola hidup sehat dan ramah lingkunganmu.',
                              style: RecipeText.muted,
                            ),
                            const SizedBox(height: 24),
                            TextFormField(
                              controller: _username,
                              enabled: !_submitting,
                              autofillHints: const [AutofillHints.username],
                              decoration: _decoration(
                                'Nama pengguna',
                                Icons.person_outline,
                              ),
                              textInputAction: TextInputAction.next,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Masukkan nama pengguna.'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _password,
                              enabled: !_submitting,
                              obscureText: true,
                              autofillHints: const [AutofillHints.password],
                              decoration: _decoration(
                                'Kata sandi',
                                Icons.lock_outline,
                              ),
                              onFieldSubmitted: (_) => _login(),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'Masukkan kata sandi.'
                                  : null,
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                _error!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: _submitting ? null : _login,
                              style: FilledButton.styleFrom(
                                backgroundColor: RecipeColors.olive,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _submitting ? 'Sedang masuk…' : 'Masuk',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Belum punya akun?',
                            style: RecipeText.muted,
                          ),
                          TextButton(
                            onPressed: _submitting
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const RegistrationPage(),
                                    ),
                                  ),
                            style: TextButton.styleFrom(
                              foregroundColor: RecipeColors.olive,
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Text('Daftar akun'),
                          ),
                        ],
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
