import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import 'package:kosehat_mobile/models/habit.dart';
import 'package:kosehat_mobile/services/habit_service.dart';
import 'package:kosehat_mobile/widgets/left_drawer.dart';

class HabitTrackerPage extends StatefulWidget {
  const HabitTrackerPage({super.key});

  @override
  State<HabitTrackerPage> createState() => _HabitTrackerPageState();
}

class _HabitTrackerPageState extends State<HabitTrackerPage> {
  static const _olive = Color(0xFF3F4A17);
  static const _yellow = Color(0xFFF3DF83);

  HabitService? _service;
  HabitDashboard? _dashboard;
  String? _errorMessage;
  bool _loading = true;
  bool _actionInProgress = false;
  DateTime _selectedDate = DateTime.now();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_service != null) return;
    _service = HabitService(context.read<CookieRequest>());
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final dashboard = await _service!.fetchHabits(date: _selectedDate);
      if (mounted) setState(() => _dashboard = dashboard);
    } on HabitApiException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage =
            'Tidak dapat memuat data habit. Pastikan Anda sudah login.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String successMessage,
  ) async {
    setState(() => _actionInProgress = true);
    try {
      await action();
      await _loadDashboard();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successMessage)),
        );
      }
    } on HabitApiException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('Aksi gagal dilakukan.');
    } finally {
      if (mounted) setState(() => _actionInProgress = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health & Habit Tracker'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadDashboard,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _actionInProgress ? null : _showExerciseDialog,
        icon: const Icon(Icons.add),
        label: const Text('Catat olahraga'),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _dashboard == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null && _dashboard == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.teal),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadDashboard,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final dashboard = _dashboard!;
    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          _buildIntro(),
          const SizedBox(height: 12),
          _buildDateSelector(),
          const SizedBox(height: 16),
          _buildSummary(dashboard.summary),
          const SizedBox(height: 16),
          _buildHabitSection(dashboard.habits),
          const SizedBox(height: 16),
          _buildHydrationCard(dashboard.summary.hydration),
          const SizedBox(height: 12),
          _buildSleepCard(dashboard.summary.sleep),
          const SizedBox(height: 12),
          _buildConsistencyCard(dashboard.summary.weeklyConsistency),
        ],
      ),
    );
  }

  Widget _buildIntro() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TRACKER KESEHATAN',
            style: TextStyle(
              color: _olive.withValues(alpha: 0.75),
              letterSpacing: 1.1,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kenali pola yang bikin badanmu terasa lebih enak.',
            style: TextStyle(
              color: _olive,
              fontFamily: 'Georgia',
              fontSize: 25,
              height: 1.1,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Catat kebiasaan sederhana dan lihat hubungan antara tidur, '
            'hidrasi, serta energi harian.',
            style: TextStyle(
              color: Colors.blueGrey.shade700,
              fontSize: 14,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    final start = _selectedDate.subtract(
      Duration(days: _selectedDate.weekday - 1),
    );
    return Column(
      children: [
        Text(
          _monthLabel(_selectedDate.month),
          style: const TextStyle(
            color: _olive,
            fontFamily: 'Georgia',
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
          final date = start.add(Duration(days: index));
          final selected = date.year == _selectedDate.year &&
              date.month == _selectedDate.month &&
              date.day == _selectedDate.day;
              return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              setState(() => _selectedDate = date);
              _loadDashboard();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: selected ? _olive : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? _olive : Colors.black12,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _weekdayLabel(date.weekday),
                    style: TextStyle(
                      color: selected ? Colors.white70 : Colors.black54,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: selected ? Colors.white : _olive,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _weekdayLabel(int weekday) {
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return labels[weekday - 1];
  }

  String _monthLabel(int month) {
    const labels = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return labels[month - 1];
  }

  Widget _buildSummary(HabitSummary summary) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Streak aktif',
            value: '${summary.streak} hari',
            icon: Icons.local_fire_department_outlined,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            label: 'Kebiasaan selesai',
            value: '${summary.completed}/${summary.total}',
            icon: Icons.check_circle_outline,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            label: 'Waktu fokus',
            value: summary.focusTime,
            icon: Icons.schedule,
          ),
        ),
      ],
    );
  }

  Widget _buildHabitSection(List<HabitEntry> habits) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kebiasaan hari ini',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (habits.isEmpty)
              const Text('Belum ada kebiasaan. Tambahkan catatan olahraga '
                  'untuk memulai.')
            else
              ...habits.map(_buildHabitTile),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitTile(HabitEntry habit) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(
        width: 48,
        height: 48,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            _categoryAsset(habit.category),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: habit.isCompleted ? Colors.teal : Colors.teal.shade50,
              child: Icon(
                Icons.check,
                color: habit.isCompleted ? Colors.white : Colors.teal,
              ),
            ),
          ),
        ),
      ),
      title: Text(habit.title),
      subtitle: Text('${habit.currentValue}/${habit.targetValue} ${habit.unit} '
          '(${habit.progressPercent}%)'),
      trailing: IconButton(
        tooltip: habit.isCompleted ? 'Batalkan selesai' : 'Tandai selesai',
        onPressed: _actionInProgress
            ? null
            : () => _runAction(
                  () => _service!.toggleHabit(habit.id),
                  'Status kebiasaan diperbarui.',
                ),
        icon: Icon(
          habit.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          color: habit.isCompleted ? Colors.teal : null,
        ),
      ),
      onTap: _actionInProgress ? null : () => _showProgressDialog(habit),
    );
  }

  Widget _buildHydrationCard(HydrationSummary hydration) {
    return Card(
      color: const Color(0xFFE5F2F8),
      child: ListTile(
        leading: const Icon(Icons.water_drop_outlined, color: Colors.blue),
        title: const Text('Hidrasi'),
        subtitle: Text('${hydration.amountMl} / ${hydration.targetMl} ml'),
        trailing: FilledButton(
          onPressed: _actionInProgress ? null : _showHydrationDialog,
          child: const Text('+ Air'),
        ),
      ),
    );
  }

  Widget _buildSleepCard(SleepSummary sleep) {
    return Card(
      color: const Color(0xFFE8E8F8),
      child: ListTile(
        leading: const Icon(Icons.bedtime_outlined, color: Colors.indigo),
        title: const Text('Kualitas tidur'),
        subtitle: Text('${sleep.lastNight} - target ${sleep.target}'),
        trailing: Text(sleep.status.isEmpty ? '-' : sleep.status),
        onTap: _actionInProgress ? null : _showSleepDialog,
      ),
    );
  }

  Widget _buildConsistencyCard(List<WeeklyConsistency> consistency) {
    if (consistency.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Konsistensi mingguan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: consistency.map((item) {
                  final height =
                      20.0 + (item.percent.clamp(0, 100) * 0.8).toDouble();
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('${item.percent}%',
                              style: const TextStyle(fontSize: 10)),
                          const SizedBox(height: 4),
                          Container(
                            height: height,
                            decoration: BoxDecoration(
                              color: item.isCurrent ? _olive : const Color(0xFFE3EAC2),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(7),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(item.dayName, style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _yellow.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: _olive),
                  SizedBox(width: 8),
                  Expanded(child: Text('Konsistensi kecil setiap hari membantu '
                      'membentuk kebiasaan yang lebih sehat.')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _categoryAsset(String category) {
    switch (category) {
      case 'water':
        return 'assets/habit_icons/water.png';
      case 'sleep':
        return 'assets/habit_icons/sleep.png';
      case 'exercise':
        return 'assets/habit_icons/exercise.png';
      case 'food':
        return 'assets/habit_icons/food.png';
      case 'mindfulness':
        return 'assets/habit_icons/mindfulness.png';
      default:
        return 'assets/habit_icons/mindfulness.png';
    }
  }

  Future<void> _showExerciseDialog() async {
    final title = TextEditingController(text: 'Olahraga ringan');
    final target = TextEditingController(text: '1');
    final unit = TextEditingController(text: 'kali');
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Catat olahraga'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: title,
              decoration: const InputDecoration(labelText: 'Aktivitas')),
          TextField(controller: target, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target')),
          TextField(controller: unit,
              decoration: const InputDecoration(labelText: 'Satuan')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context,
              [title.text, target.text, unit.text]), child: const Text('Simpan')),
        ],
      ),
    );
    title.dispose();
    target.dispose();
    unit.dispose();
    if (result == null || !mounted) return;
    final targetValue = int.tryParse(result[1]);
    if (result[0].trim().isEmpty || targetValue == null || targetValue < 1) {
      _showMessage('Aktivitas dan target harus diisi dengan benar.');
      return;
    }
    await _runAction(
      () => _service!.addHabit(
        title: result[0].trim(),
        category: 'exercise',
        targetValue: targetValue,
        unit: result[2].trim().isEmpty ? 'kali' : result[2].trim(),
      ),
      'Catatan olahraga ditambahkan.',
    );
  }

  Future<void> _showProgressDialog(HabitEntry habit) async {
    final controller = TextEditingController(text: '1');
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Tambah progress ${habit.title}'),
        content: TextField(controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Tambahan (${habit.unit})')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context,
              int.tryParse(controller.text)), child: const Text('Simpan')),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value < 1 || !mounted) return;
    await _runAction(() => _service!.addHabitProgress(habit.id, value),
        'Progress kebiasaan diperbarui.');
  }

  Future<void> _showHydrationDialog() async {
    final controller = TextEditingController(text: '500');
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah hidrasi'),
        content: TextField(controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Jumlah (ml)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context,
              int.tryParse(controller.text)), child: const Text('Simpan')),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value < 1 || !mounted) return;
    await _runAction(() => _service!.addHydration(value),
        'Hidrasi berhasil ditambahkan.');
  }

  Future<void> _showSleepDialog() async {
    final target = TextEditingController(text: '7.5');
    final hours = TextEditingController(text: '7');
    final minutes = TextEditingController(text: '30');
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Catat tidur'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: target,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Target (jam)')),
          TextField(controller: hours, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Durasi jam')),
          TextField(controller: minutes, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Durasi menit')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context,
              [target.text, hours.text, minutes.text]),
              child: const Text('Simpan')),
        ],
      ),
    );
    target.dispose();
    hours.dispose();
    minutes.dispose();
    if (result == null || !mounted) return;
    final targetHours = double.tryParse(result[0]);
    final sleepHours = int.tryParse(result[1]);
    final sleepMinutes = int.tryParse(result[2]);
    if (targetHours == null || sleepHours == null || sleepMinutes == null ||
        targetHours < 1 || sleepHours < 0 || sleepHours > 23 ||
        sleepMinutes < 0 || sleepMinutes > 59) {
      _showMessage('Durasi tidur tidak valid.');
      return;
    }
    await _runAction(
      () => _service!.saveSleep(
        targetHours: targetHours,
        sleepHours: sleepHours,
        sleepMinutes: sleepMinutes,
      ),
      'Catatan tidur berhasil disimpan.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: Colors.teal),
          const SizedBox(height: 8),
          Text(label),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}
