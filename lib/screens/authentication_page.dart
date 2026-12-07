import 'package:flutter/material.dart';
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
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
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
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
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

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (name.isNotEmpty || username.isNotEmpty)
                  Text(
                    name.isEmpty ? username : name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                if (name.isNotEmpty && username.isNotEmpty) Text(username),
                if (email.isNotEmpty) Text(email),
                if (location.isNotEmpty) Text(location),
                if (bio.isNotEmpty) Text(bio),
                const SizedBox(height: 24),
                Text(
                  'Preferensi kesehatan',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                _choice('Target utama kesehatan', _healthGoal, _healthGoals, (
                  value,
                ) {
                  _healthGoal = value;
                }),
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
                  decoration: const InputDecoration(
                    labelText: 'Target kalori harian (kcal)',
                    border: OutlineInputBorder(),
                  ),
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
                  decoration: const InputDecoration(
                    labelText: 'Target air harian (liter)',
                    border: OutlineInputBorder(),
                  ),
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
                  decoration: const InputDecoration(
                    labelText: 'Alergi atau preferensi diet',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving ? 'Sedang menyimpan…' : 'Simpan preferensi',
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
