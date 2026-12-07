import 'package:flutter/material.dart';
import 'package:kosehat_mobile/models/meal_plan.dart';
import 'package:kosehat_mobile/services/meal_plan_api.dart';
import 'package:kosehat_mobile/widgets/left_drawer.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

const _types = {
  'sarapan': 'Sarapan',
  'siang': 'Makan siang',
  'malam': 'Makan malam',
  'camilan': 'Camilan',
};

class MealPlannerPage extends StatefulWidget {
  const MealPlannerPage({super.key});
  @override
  State<MealPlannerPage> createState() => _MealPlannerPageState();
}

class _MealPlannerPageState extends State<MealPlannerPage> {
  late final MealPlanApi api;
  late Future<List<MealPlan>> plans;
  @override
  void initState() {
    super.initState();
    api = MealPlanApi(context.read<CookieRequest>());
    plans = api.fetchPlans();
  }

  Future<void> refresh() async {
    final f = api.fetchPlans();
    setState(() => plans = f);
    await f;
  }

  Future<void> add() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CreateMealPlanPage(api: api)),
    );
    if (saved == true && mounted) setState(() => plans = api.fetchPlans());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Rencana Makan'),
      backgroundColor: Colors.teal,
      foregroundColor: Colors.white,
    ),
    drawer: const LeftDrawer(),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: add,
      icon: const Icon(Icons.add),
      label: const Text('Tambah rencana'),
    ),
    body: FutureBuilder<List<MealPlan>>(
      future: plans,
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator());
        if (s.hasError)
          return _empty(
            'Rencana belum bisa dimuat',
            s.error.toString(),
            Icon(Icons.cloud_off),
            TextButton(onPressed: refresh, child: const Text('Coba lagi')),
          );
        final data = s.data ?? [];
        if (data.isEmpty)
          return _empty(
            'Belum ada rencana makan',
            'Catat menu dan pantau penggunaan kemasan sekali pakai.',
            const Icon(Icons.restaurant_menu),
            FilledButton.icon(
              onPressed: add,
              icon: const Icon(Icons.add),
              label: const Text('Buat rencana'),
            ),
          );
        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Rencanakan menu, jaga anggaran, dan kurangi sampah kemasan.',
                  ),
                ),
              ),
              ...data.map(
                (m) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${m.date.day}/${m.date.month}/${m.date.year}  |  ${_types[m.mealType] ?? m.mealType}',
                        ),
                        Wrap(
                          spacing: 6,
                          children: [
                            Chip(
                              label: Text(
                                m.isHomemade
                                    ? 'Masak sendiri'
                                    : 'Makanan siap saji',
                              ),
                            ),
                            Chip(
                              avatar: const Icon(Icons.recycling, size: 16),
                              label: Text(
                                '${m.packagingUsed} kemasan sekali pakai',
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Rp ${_money(m.estimatedCost)}${m.calories == null ? '' : '  |  ${m.calories} kkal'}',
                        ),
                        if (m.notes.isNotEmpty) Text(m.notes),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
  Widget _empty(String title, String detail, Widget icon, Widget action) =>
      Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              Text(detail, textAlign: TextAlign.center),
              action,
            ],
          ),
        ),
      );
}

class CreateMealPlanPage extends StatefulWidget {
  const CreateMealPlanPage({super.key, required this.api});
  final MealPlanApi api;
  @override
  State<CreateMealPlanPage> createState() => _CreateMealPlanPageState();
}

class _CreateMealPlanPageState extends State<CreateMealPlanPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      cost = TextEditingController(text: '0'),
      calories = TextEditingController(),
      packaging = TextEditingController(text: '0'),
      notes = TextEditingController();
  DateTime date = DateTime.now();
  String type = 'sarapan';
  bool homemade = true, saving = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    cost.dispose();
    calories.dispose();
    packaging.dispose();
    notes.dispose();
    super.dispose();
  }

  String? nonnegative(String? v, {bool optional = false}) {
    if (optional && (v == null || v.trim().isEmpty)) return null;
    final n = int.tryParse(v?.trim() ?? '');
    return n == null || n < 0 ? 'Masukkan angka nol atau lebih.' : null;
  }

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await widget.api.createPlan(
        MealPlan(
          date: date,
          mealType: type,
          name: name.text.trim(),
          estimatedCost: int.parse(cost.text),
          calories: calories.text.trim().isEmpty
              ? null
              : int.parse(calories.text),
          isHomemade: homemade,
          packagingUsed: int.parse(packaging.text),
          notes: notes.text.trim(),
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on Exception catch (e) {
      if (mounted)
        setState(() {
          saving = false;
          error = e is MealPlanApiException
              ? e.message
              : 'Gagal menyimpan. Periksa koneksi dan coba lagi.';
        });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tambah rencana makan')),
    body: SafeArea(
      child: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nama makanan',
                hintText: 'Contoh: nasi telur dan tumis sayur',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Nama makanan wajib diisi.'
                  : v.trim().length > 120
                  ? 'Nama maksimal 120 karakter.'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: type,
              decoration: const InputDecoration(
                labelText: 'Waktu makan',
                border: OutlineInputBorder(),
              ),
              items: _types.entries
                  .map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                  )
                  .toList(),
              onChanged: saving
                  ? null
                  : (v) {
                      if (v != null) setState(() => type = v);
                    },
            ),
            OutlinedButton.icon(
              onPressed: saving
                  ? null
                  : () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) setState(() => date = d);
                    },
              icon: const Icon(Icons.calendar_month),
              label: Text('Tanggal: ${date.day}/${date.month}/${date.year}'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: cost,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Perkiraan biaya (Rp)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => nonnegative(v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: calories,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kalori (kkal, opsional)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => nonnegative(v, optional: true),
            ),
            SwitchListTile(
              value: homemade,
              onChanged: saving ? null : (v) => setState(() => homemade = v),
              title: const Text('Masak sendiri'),
              subtitle: Text(
                homemade
                    ? 'Menu dibuat sendiri'
                    : 'Makanan cepat saji atau siap saji',
              ),
              secondary: Icon(
                homemade ? Icons.home_outlined : Icons.fastfood_outlined,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: packaging,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kemasan sekali pakai',
                helperText: 'Jumlah bungkus, kotak, atau wadah dari menu ini',
                border: OutlineInputBorder(),
              ),
              validator: (v) => nonnegative(v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: notes,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: saving ? null : save,
              icon: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(saving ? 'Menyimpan…' : 'Simpan rencana'),
            ),
          ],
        ),
      ),
    ),
  );
}

String _money(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    b.write(s[i]);
    if ((s.length - i - 1) > 0 && (s.length - i - 1) % 3 == 0) b.write('.');
  }
  return b.toString();
}
