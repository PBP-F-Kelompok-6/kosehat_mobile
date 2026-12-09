import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';
import 'package:url_launcher/url_launcher.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _registrationUrl = Uri.parse(ApiConfig.url('/auth/register/'));
  bool _opening = false;
  bool _showError = false;

  Future<void> _openRegistration() async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _showError = false;
    });

    final mobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    var opened = mobile && await _launch(LaunchMode.inAppBrowserView);
    if (!mounted) return;
    if (!opened) {
      opened = await _launch(LaunchMode.externalApplication);
    }
    if (!mounted) return;
    setState(() {
      _opening = false;
      _showError = !opened;
    });
  }

  Future<bool> _launch(LaunchMode mode) async {
    try {
      return await launchUrl(_registrationUrl, mode: mode);
    } on Exception {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RecipeColors.background,
      appBar: recipeAppBar(
        title: const RecipeBrandTitle(
          title: 'Daftar',
          subtitle: 'KOSEHAT • LIVE HEALTHY, LIVE GREEN',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: RecipePanel(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Buat akun KoSehat', style: RecipeText.heading),
                    const SizedBox(height: 12),
                    const Text(
                      'Isi formulir pendaftaran KoSehat. Setelah berhasil, '
                      'kembali ke halaman Masuk dan gunakan akun barumu.',
                      style: RecipeText.body,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _opening ? null : _openRegistration,
                      style: FilledButton.styleFrom(
                        backgroundColor: RecipeColors.olive,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _opening ? 'Membuka formulir…' : 'Buka formulir daftar',
                      ),
                    ),
                    if (_showError) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Formulir tidak dapat dibuka. Coba lagi atau salin tautan ini.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      SelectableText(_registrationUrl.toString()),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
