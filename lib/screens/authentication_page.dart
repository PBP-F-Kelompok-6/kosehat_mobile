import 'package:flutter/material.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';
import 'package:kosehat_mobile/services/auth_api.dart';
import 'package:kosehat_mobile/widgets/left_drawer.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

class AuthenticationPage extends StatefulWidget {
  const AuthenticationPage({super.key});

  @override
  State<AuthenticationPage> createState() => _AuthenticationPageState();
}

class _AuthenticationPageState extends State<AuthenticationPage> {
  late final AuthApi _auth;
  late Future<Map<String, dynamic>> _profile;

  @override
  void initState() {
    super.initState();
    _auth = AuthApi(context.read<CookieRequest>());
    _profile = _auth.loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RecipeColors.background,
      appBar: recipeAppBar(
        title: const RecipeBrandTitle(
          title: 'Profil Pengguna',
          subtitle: 'KOSEHAT • LIVE HEALTHY, LIVE GREEN',
        ),
      ),
      drawer: const LeftDrawer(),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: RecipeColors.olive),
            );
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      error is AuthApiException
                          ? error.message
                          : 'Profil tidak dapat dimuat.',
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: RecipeColors.olive,
                      ),
                      onPressed: () =>
                          setState(() => _profile = _auth.loadProfile()),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }
          return _PreferencesForm(auth: _auth, profile: snapshot.requireData);
        },
      ),
    );
  }
}

class _PreferencesForm extends StatefulWidget {
  const _PreferencesForm({required this.auth, required this.profile});

  final AuthApi auth;
  final Map<String, dynamic> profile;

  @override
  State<_PreferencesForm> createState() => _PreferencesFormState();
}

class _PreferencesFormState extends State<_PreferencesForm> {
  static const _healthGoals = {
    'WEIGHT_LOSS': 'Menurunkan berat badan',
    'MAINTAIN_WEIGHT': 'Menjaga berat badan',
    'MUSCLE_GAIN': 'Meningkatkan massa otot',
    'EAT_HEALTHIER': 'Pola makan lebih sehat dan berkelanjutan',
    'INCREASE_ENERGY': 'Meningkatkan tingkat energi',
  };
  static const _activityLevels = {
    'SEDENTARY': 'Jarang berolahraga',
    'LIGHT': 'Ringan (1–3 hari/minggu)',
    'MODERATE': 'Sedang (3–5 hari/minggu)',
    'ACTIVE': 'Aktif (6–7 hari/minggu)',
  };

  final _formKey = GlobalKey<FormState>();
  late String? _healthGoal;
  late String? _activityLevel;
  late final TextEditingController _calories;
  late final TextEditingController _water;
  late final TextEditingController _restrictions;
  bool _saving = false;

  String _field(String key) => widget.profile[key]?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    _healthGoal = _field('health_goal');
    _activityLevel = _field('activity_level');
    _calories = TextEditingController(text: _field('daily_calorie_target'));
    _water = TextEditingController(text: _field('daily_water_intake_target'));
    _restrictions = TextEditingController(text: _field('dietary_restrictions'));
  }

  @override
  void dispose() {
    _calories.dispose();
    _water.dispose();
    _restrictions.dispose();
    super.dispose();
  }

  static double? _parseWater(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    var message = 'Preferensi kesehatan tersimpan.';
    try {
      await widget.auth.savePreferences({
        'health_goal': _healthGoal!,
        'activity_level': _activityLevel!,
        'daily_calorie_target': int.parse(_calories.text.trim()),
        'daily_water_intake_target': _parseWater(_water.text)!,
        'dietary_restrictions': _restrictions.text.trim(),
      });
    } on AuthApiException catch (error) {
      message = error.message;
    } on Exception {
      message = 'Preferensi tidak dapat disimpan. Coba lagi.';
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  static InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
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

  Widget _choice(
    String label,
    String? current,
    Map<String, String> options,
    ValueChanged<String?> onChanged,
  ) {
    final choices = Map.of(options);
    if (current != null && current.isNotEmpty) {
      choices.putIfAbsent(current, () => current);
    }
    return DropdownButtonFormField<String>(
      initialValue: choices.containsKey(current) ? current : null,
      isExpanded: true,
      decoration: _decoration(label),
      items: [
        for (final option in choices.entries)
          DropdownMenuItem(
            value: option.key,
            child: Text(option.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: _saving ? null : onChanged,
      validator: (value) => value == null ? 'Pilih salah satu.' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final username = _field('username');
    final name = "${_field('first_name')} ${_field('last_name')}".trim();
    final email = _field('email');
    final location = _field('location');
    final bio = _field('bio');
    final display = name.isEmpty ? username : name;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Profil & Target Kesehatan',
                  style: RecipeText.heading,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Kelola informasi akun dan sesuaikan target hidup sehatmu.',
                  style: RecipeText.muted,
                ),
                const SizedBox(height: 16),
                RecipePanel(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: RecipeColors.yellow,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          display.isEmpty ? '?' : display[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: RecipeColors.olive,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (display.isNotEmpty)
                              Text(display, style: RecipeText.cardTitle),
                            if (name.isNotEmpty && username.isNotEmpty)
                              Text('@$username', style: RecipeText.muted),
                            if (email.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(email, style: RecipeText.body),
                            ],
                            if (location.isNotEmpty)
                              Text(location, style: RecipeText.muted),
                            if (bio.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(bio, style: RecipeText.body),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                RecipePanel(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Preferensi kesehatan',
                        style: RecipeText.section,
                      ),
                      const SizedBox(height: 16),
                      _choice(
                        'Target utama kesehatan',
                        _healthGoal,
                        _healthGoals,
                        (value) {
                          _healthGoal = value;
                        },
                      ),
                      const SizedBox(height: 16),
                      _choice(
                        'Tingkat aktivitas fisik',
                        _activityLevel,
                        _activityLevels,
                        (value) {
                          _activityLevel = value;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _calories,
                        enabled: !_saving,
                        keyboardType: TextInputType.number,
                        decoration: _decoration('Target kalori harian (kcal)'),
                        validator: (value) {
                          final calories = int.tryParse(value?.trim() ?? '');
                          return calories == null || calories <= 0
                              ? 'Masukkan bilangan bulat positif.'
                              : null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _water,
                        enabled: !_saving,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _decoration('Target air harian (liter)'),
                        validator: (value) {
                          final water = _parseWater(value ?? '');
                          return water == null || !water.isFinite || water <= 0
                              ? 'Masukkan jumlah liter yang lebih dari nol.'
                              : null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _restrictions,
                        enabled: !_saving,
                        maxLength: 255,
                        decoration: _decoration('Alergi atau preferensi diet'),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: RecipeColors.olive,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _saving ? 'Sedang menyimpan…' : 'Simpan preferensi',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
