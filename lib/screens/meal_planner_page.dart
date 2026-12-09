import 'package:flutter/material.dart';
import 'package:kosehat_mobile/models/meal_plan.dart';
import 'package:kosehat_mobile/services/meal_plan_api.dart';
import 'package:kosehat_mobile/widgets/left_drawer.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

const _olive = Color(0xFF394719);
const _oliveDark = Color(0xFF2F3B12);
const _cream = Color(0xFFF7F5E8);
const _yellow = Color(0xFFE9DA72);
const _softGreen = Color(0xFFEEF0D9);
const _mealTypes = <String, String>{
  'sarapan': 'Sarapan',
  'siang': 'Makan siang',
  'malam': 'Makan malam',
  'camilan': 'Camilan',
};
const _weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

class MealPlannerPage extends StatefulWidget {
  const MealPlannerPage({super.key});
  @override
  State<MealPlannerPage> createState() => _MealPlannerPageState();
}

class _MealPlannerPageState extends State<MealPlannerPage> {
  late final MealPlanApi api;
  late Future<List<MealPlan>> plans;
  DateTime selectedDay = _day(DateTime.now());

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime get _monday {
    final today = _day(DateTime.now());
    return today.subtract(Duration(days: today.weekday - 1));
  }

  @override
  void initState() {
    super.initState();
    api = MealPlanApi(context.read<CookieRequest>());
    plans = api.fetchPlans();
  }

  Future<void> refresh() async {
    final future = api.fetchPlans();
    setState(() => plans = future);
    try {
      await future;
    } catch (_) {
      // The FutureBuilder below renders the request error in the page.
    }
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
    backgroundColor: _cream,
    appBar: AppBar(
      backgroundColor: _olive,
      foregroundColor: Colors.white,
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _yellow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.eco_outlined, color: _oliveDark),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KoSehat',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              Text(
                'UI  •  HIDUP SEHAT',
                style: TextStyle(fontSize: 9, letterSpacing: 1.1),
              ),
            ],
          ),
        ],
      ),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 16),
          child: CircleAvatar(
            backgroundColor: _yellow,
            foregroundColor: _oliveDark,
            child: Text('NA', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    ),
    drawer: const LeftDrawer(),
    floatingActionButton: FloatingActionButton.extended(
      backgroundColor: _olive,
      foregroundColor: Colors.white,
      onPressed: add,
      icon: const Icon(Icons.add),
      label: const Text('Tambah menu'),
    ),
    body: FutureBuilder<List<MealPlan>>(
      future: plans,
      builder: (context, snapshot) {
        final all = snapshot.data ?? const <MealPlan>[];
        final week = all.where((m) {
          final d = _day(m.date);
          return !d.isBefore(_monday) &&
              d.isBefore(_monday.add(const Duration(days: 7)));
        }).toList();
        final dayPlans = week.where((m) => _day(m.date) == selectedDay).toList()
          ..sort(
            (a, b) =>
                (_mealTypes.keys.toList().indexOf(a.mealType))
                    .compareTo(_mealTypes.keys.toList().indexOf(b.mealType)),
          );
        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
            children: [
              const Text(
                'PERENCANAAN MINGGUAN',
                style: TextStyle(
                  color: Color(0xFF738238),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Makan cukup, belanja bijak, sampah lebih sedikit.',
                style: TextStyle(
                  fontFamily: 'serif',
                  color: _oliveDark,
                  fontSize: 27,
                  height: 1.12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Atur menu realistis untuk dapur kos dengan pilihan lokal dan anggaran mahasiswa.',
                style: TextStyle(color: Colors.brown.shade700, height: 1.45),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _olive,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 13,
                      ),
                    ),
                    onPressed: add,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Tambah menu'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _olive,
                      side: const BorderSide(color: Color(0xFFE3E0CF)),
                      padding: const EdgeInsets.all(13),
                      shape: const CircleBorder(),
                    ),
                    onPressed: refresh,
                    child: const Icon(Icons.notifications_none, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _weekPicker(),
              const SizedBox(height: 22),
              _summaryCards(
                week,
                snapshot.connectionState == ConnectionState.waiting,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'MENU ${_dateLabel(selectedDay).toUpperCase()}',
                      style: const TextStyle(
                        color: Color(0xFF738238),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _olive,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (snapshot.hasError)
                _apiError(snapshot.error)
              else if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(
                    child: CircularProgressIndicator(color: _olive),
                  ),
                )
              else if (dayPlans.isEmpty)
                _noMeals()
              else
                ...dayPlans.map(_mealCard),
            ],
          ),
        );
      },
    ),
  );

  Widget _weekPicker() => Row(
    children: List.generate(7, (i) {
      final day = _monday.add(Duration(days: i));
      final selected = _day(day) == selectedDay;
      return Expanded(
        child: Padding(
          padding: EdgeInsets.only(right: i == 6 ? 0 : 6),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => selectedDay = _day(day)),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: selected ? _olive : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? _olive : const Color(0xFFE5E1D0),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    _weekdays[i],
                    style: TextStyle(
                      fontSize: 10,
                      color: selected ? Colors.white70 : Colors.brown.shade500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day.day.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : _oliveDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }),
  );

  Widget _summaryCards(List<MealPlan> week, bool loading) {
    final homemade = week.where((m) => m.isHomemade).length;
    final cost = week.fold<int>(0, (sum, m) => sum + m.estimatedCost);
    final packaging = week.fold<int>(0, (sum, m) => sum + m.packagingUsed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'RINGKASAN MINGGU INI',
          style: TextStyle(
            color: Color(0xFF738238),
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _statCard(
                'Menu direncanakan',
                loading ? '…' : '${week.length}',
                'menu minggu ini',
                Icons.restaurant_menu,
                _yellow,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                'Anggaran',
                loading ? '…' : 'Rp ${_money(cost)}',
                'total perkiraan',
                Icons.payments_outlined,
                _softGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _statCard(
                'Masak sendiri',
                loading ? '…' : '$homemade / ${week.length}',
                'menu rumahan',
                Icons.eco_outlined,
                _softGreen,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                'Kemasan sekali pakai',
                loading ? '…' : '$packaging',
                'wadah tercatat',
                Icons.recycling_outlined,
                _yellow,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard(
    String title,
    String value,
    String caption,
    IconData icon,
    Color tint,
  ) => Container(
    constraints: const BoxConstraints(minHeight: 116),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE8E4D5)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 11, color: Colors.brown.shade500),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: _olive),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: _oliveDark,
          ),
        ),
        Text(
          caption,
          style: TextStyle(fontSize: 10, color: Colors.brown.shade400),
        ),
      ],
    ),
  );

  Widget _apiError(Object? error) {
    final message = error is MealPlanApiException
        ? error.message
        : 'Tidak dapat mengambil rencana makan dari server.';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAD7B6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.cloud_off_outlined, color: _olive),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data belum dapat dimuat',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _oliveDark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(message, style: const TextStyle(height: 1.35)),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: refresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _noMeals() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE8E4D5)),
    ),
    child: Column(
      children: [
        const Icon(Icons.soup_kitchen_outlined, size: 36, color: _olive),
        const SizedBox(height: 8),
        const Text(
          'Belum ada menu untuk hari ini',
          style: TextStyle(fontWeight: FontWeight.w700, color: _oliveDark),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tambahkan rencana makan agar jadwal dan kemasannya tercatat.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: add,
          icon: const Icon(Icons.add),
          label: const Text('Tambah menu'),
        ),
      ],
    ),
  );

  Widget _mealCard(MealPlan m) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xFFE8E4D5)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  m.name,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _oliveDark,
                  ),
                ),
              ),
              Text(
                _mealTypes[m.mealType] ?? m.mealType,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _olive,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _pill(
                m.isHomemade ? Icons.home_outlined : Icons.fastfood_outlined,
                m.isHomemade ? 'Masak sendiri' : 'Makanan siap saji',
              ),
              _pill(
                Icons.recycling_outlined,
                '${m.packagingUsed} kemasan sekali pakai',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.payments_outlined, size: 17, color: _olive),
              const SizedBox(width: 5),
              Text(
                'Rp ${_money(m.estimatedCost)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (m.calories != null) ...[
                const SizedBox(width: 14),
                const Icon(
                  Icons.local_fire_department_outlined,
                  size: 17,
                  color: _olive,
                ),
                const SizedBox(width: 4),
                Text('${m.calories} kkal'),
              ],
            ],
          ),
          if (m.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(m.notes, style: TextStyle(color: Colors.brown.shade600)),
          ],
        ],
      ),
    ),
  );

  Widget _pill(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: _softGreen,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: _olive),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 11, color: _oliveDark)),
      ],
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
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _cost = TextEditingController(text: '0');
  final _calories = TextEditingController();
  final _ingredients = TextEditingController();
  final _packaging = TextEditingController(text: '0');
  final _notes = TextEditingController();
  DateTime _date = DateTime.now();
  String _mealType = 'sarapan';
  bool _isHomemade = true;
  bool _saving = false;
  bool _estimating = false;
  String? _error;
  String? _estimateError;
  int? _estimatedKcal;
  List<Map<String, dynamic>> _estimatedItems = [];

  @override
  void dispose() {
    _name.dispose();
    _cost.dispose();
    _calories.dispose();
    _ingredients.dispose();
    _packaging.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _estimateCalories() async {
    if (_estimating || _ingredients.text.trim().isEmpty) {
      setState(
        () =>
            _estimateError = 'Isi bahan terlebih dahulu, satu bahan per baris.',
      );
      return;
    }
    setState(() {
      _estimating = true;
      _estimateError = null;
      _estimatedKcal = null;
      _estimatedItems = [];
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Sedang menghitung kalori…'),
          duration: Duration(seconds: 20),
        ),
      );
    try {
      final result = await widget.api.estimateCalories(
        _ingredients.text.trim(),
      );
      final kcal = (result['kcal'] as num).round();
      final rawItems = result['items'] as List;
      if (!mounted) return;
      setState(() {
        _estimatedKcal = kcal;
        _calories.text = kcal.toString();
        _estimatedItems = rawItems
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        _estimating = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Estimasi selesai: $kcal kkal')));
    } on Exception catch (e) {
      if (!mounted) return;
      final message = e is MealPlanApiException
          ? e.message
          : 'Estimasi gagal: $e';
      setState(() {
        _estimating = false;
        _estimateError = message;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String? _integer(String? value, {bool optional = false}) {
    if (optional && (value == null || value.trim().isEmpty)) return null;
    final n = int.tryParse(value?.trim() ?? '');
    return n == null || n < 0 ? 'Masukkan angka nol atau lebih.' : null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.createPlan(
        MealPlan(
          date: _date,
          mealType: _mealType,
          name: _name.text.trim(),
          estimatedCost: int.parse(_cost.text.trim()),
          calories: _calories.text.trim().isEmpty
              ? null
              : int.parse(_calories.text.trim()),
          isHomemade: _isHomemade,
          packagingUsed: int.parse(_packaging.text.trim()),
          notes: _notes.text.trim(),
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e is MealPlanApiException
              ? e.message
              : 'Gagal menyimpan. Periksa koneksi dan coba lagi.';
        });
      }
    }
  }

  InputDecoration _decoration(
    String label, {
    String? hint,
    String? helper,
    IconData? icon,
  }) => InputDecoration(
    labelText: label,
    hintText: hint,
    helperText: helper,
    prefixIcon: icon == null ? null : Icon(icon, color: _olive),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE5E1D0)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE5E1D0)),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _cream,
    appBar: AppBar(
      backgroundColor: _olive,
      foregroundColor: Colors.white,
      title: const Text('Tambah menu'),
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'CATAT MENU BARU',
              style: TextStyle(
                color: Color(0xFF738238),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Isi rencana makanmu',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 27,
                fontWeight: FontWeight.w700,
                color: _oliveDark,
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                'Nama makanan',
                hint: 'Contoh: nasi telur dan tumis sayur',
                icon: Icons.restaurant,
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Nama makanan wajib diisi.'
                  : v.trim().length > 120
                  ? 'Nama maksimal 120 karakter.'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _mealType,
              decoration: _decoration('Waktu makan', icon: Icons.schedule),
              items: _mealTypes.entries
                  .map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                  )
                  .toList(),
              onChanged: _saving
                  ? null
                  : (v) {
                      if (v != null) setState(() => _mealType = v);
                    },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: _olive,
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _saving
                  ? null
                  : () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) setState(() => _date = d);
                    },
              icon: const Icon(Icons.calendar_month),
              label: Text('Tanggal: ${_date.day}/${_date.month}/${_date.year}'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cost,
              keyboardType: TextInputType.number,
              decoration: _decoration(
                'Perkiraan biaya (Rp)',
                icon: Icons.payments_outlined,
              ),
              validator: (v) => _integer(v),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E1D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HITUNG KALORI OTOMATIS',
                    style: TextStyle(
                      color: Color(0xFF738238),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _ingredients,
                    minLines: 2,
                    maxLines: 5,
                    decoration: _decoration(
                      'Bahan dan takaran (gram)',
                      hint: 'cooked white rice, 150\negg, 50',
                      helper: 'Satu bahan per baris, nama bahan dalam bahasa Inggris. Maksimal 10 bahan.',
                      icon: Icons.science_outlined,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _olive,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: _estimating || _saving
                          ? null
                          : () {
                              FocusScope.of(context).unfocus();
                              _estimateCalories();
                            },
                      icon: _estimating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.calculate_outlined),
                      label: Text(
                        _estimating ? 'Menghitung…' : 'Hitung kalori',
                      ),
                    ),
                  ),
                  if (_estimatedKcal != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Estimasi: $_estimatedKcal kkal',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _oliveDark,
                      ),
                    ),
                    ..._estimatedItems.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${item['name']} — ${item['grams']} g: ${item['kcal']} kkal',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.brown.shade600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_estimateError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _estimateError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _calories,
              keyboardType: TextInputType.number,
              decoration: _decoration(
                'Kalori (kkal, opsional)',
                icon: Icons.local_fire_department_outlined,
              ),
              validator: (v) => _integer(v, optional: true),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              value: _isHomemade,
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _isHomemade = v),
              title: const Text('Masak sendiri'),
              subtitle: Text(
                _isHomemade
                    ? 'Menu dibuat sendiri'
                    : 'Makanan cepat saji atau siap saji',
              ),
              secondary: Icon(
                _isHomemade ? Icons.home_outlined : Icons.fastfood_outlined,
                color: _olive,
              ),
              activeTrackColor: _olive,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _packaging,
              keyboardType: TextInputType.number,
              decoration: _decoration(
                'Kemasan sekali pakai',
                helper: 'Jumlah bungkus, kotak, atau wadah yang dipakai',
                icon: Icons.recycling_outlined,
              ),
              validator: (v) => _integer(v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              decoration: _decoration('Catatan (opsional)', icon: Icons.notes),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _olive,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check),
              label: Text(_saving ? 'Menyimpan…' : 'Simpan rencana'),
            ),
          ],
        ),
      ),
    ),
  );
}

String _dateLabel(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
String _money(int n) {
  final digits = n.toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    out.write(digits[i]);
    if (digits.length - i - 1 > 0 && (digits.length - i - 1) % 3 == 0) {
      out.write('.');
    }
  }
  return out.toString();
}
