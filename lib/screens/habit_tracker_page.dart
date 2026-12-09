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
  static const _pageBackground = Color(0xFFF5F5EC);
  static const _cardBorder = Color(0xFFDDE2D8);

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
        setState(
          () => _errorMessage =
              'Tidak dapat memuat data habit. Pastikan Anda sudah login.',
        );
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(successMessage)));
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
      backgroundColor: _pageBackground,
      appBar: AppBar(
        title: const Text('Health & Habit Tracker'),
        backgroundColor: _olive,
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
        key: const Key('habit-tracker-list'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _buildIntro(),
          const SizedBox(height: 12),
          _buildDateSelector(),
          const SizedBox(height: 16),
          _buildSummary(dashboard.summary),
          const SizedBox(height: 16),
          _buildHabitSection(dashboard.habits),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildSleepCard(dashboard.summary.sleep)),
              const SizedBox(width: 12),
              Expanded(child: _buildHydrationCard(dashboard.summary.hydration)),
            ],
          ),
          const SizedBox(height: 16),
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
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 8.0;
            const minimumCardWidth = 64.0;
            final fittedCardWidth = (constraints.maxWidth - gap * 6) / 7;
            final cardWidth = fittedCardWidth >= minimumCardWidth
                ? fittedCardWidth
                : minimumCardWidth;
            final contentWidth = constraints.maxWidth > cardWidth * 7 + gap * 6
                ? constraints.maxWidth
                : cardWidth * 7 + gap * 6;

            return SizedBox(
              height: 72,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: contentWidth,
                  child: Row(
                    children: [
                      for (var index = 0; index < 7; index++) ...[
                        SizedBox(
                          width: cardWidth,
                          child: _buildDateCard(
                            start.add(Duration(days: index)),
                          ),
                        ),
                        if (index < 6) const SizedBox(width: gap),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDateCard(DateTime date) {
    final selected =
        date.year == _selectedDate.year &&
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
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? _olive : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? _olive : Colors.black12),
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
    final remaining = (summary.total - summary.completed).clamp(0, summary.total);
    final habitProgress = (summary.progressPercent.clamp(0, 100) / 100).toDouble();
    final focusProgress = summary.targetFocusMinutes > 0
        ? (summary.loggedFocusMinutes / summary.targetFocusMinutes)
              .clamp(0.0, 1.0)
              .toDouble()
        : 0.0;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _SummaryCard(
              label: 'Streak aktif',
              value: '${summary.streak} hari',
              subtitle: 'Rekor terbaik: ${summary.bestStreak} hari',
              icon: Icons.local_fire_department_outlined,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SummaryCard(
              label: 'Kebiasaan selesai',
              value: '${summary.completed}/${summary.total}',
              progress: habitProgress,
              subtitle: '$remaining target belum selesai',
              icon: Icons.check_circle_outline,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SummaryCard(
              label: 'Waktu fokus',
              value: summary.focusTime,
              progress: focusProgress,
              subtitle: 'Target: ${summary.focusTarget}',
              badgeText: summary.isTargetReached ? '✓ Target tercapai!' : null,
              icon: Icons.schedule,
              onSettingsPressed: _actionInProgress ? null : _showFocusTargetDialog,
              settingsTooltip: 'Pengaturan waktu fokus',
              actionLabel: '+ Tambah',
              onActionPressed: _actionInProgress ? null : _showFocusDialog,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitSection(List<HabitEntry> habits) {
    final summary = _dashboard!.summary;
    final progress = (summary.progressPercent.clamp(0, 100) / 100).toDouble();
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFDDE2D8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Kebiasaan hari ini',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'Tambah kebiasaan',
                  onPressed: _actionInProgress ? null : _showAddHabitDialog,
                  icon: const Icon(Icons.more_horiz, color: Colors.blueGrey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _olive,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${summary.progressPercent}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${summary.completed} kebiasaan selesai hari ini',
                    style: const TextStyle(color: Colors.blueGrey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: const Color(0xFFE8EDD5),
                color: _olive,
              ),
            ),
            const SizedBox(height: 10),
            if (habits.isEmpty)
              const Text(
                'Belum ada kebiasaan. Tambahkan catatan olahraga '
                'untuk memulai.',
              )
            else
              ...habits.map(_buildHabitTile),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitTile(HabitEntry habit) {
    final progress = (habit.progressPercent.clamp(0, 100) / 100).toDouble();
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: habit.isCompleted ? const Color(0xFFFEFFF9) : Colors.white,
        border: Border.all(
          color: habit.isCompleted ? const Color(0xFFD6DD9E) : _cardBorder,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                _categoryAsset(habit.category),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: habit.isCompleted ? _olive : const Color(0xFFE8EDD5),
                  child: Icon(
                    Icons.check,
                    color: habit.isCompleted ? Colors.white : _olive,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  habit.loggedTime.isEmpty
                      ? '${habit.currentValue}/${habit.targetValue} ${habit.unit}'
                      : '${habit.currentValue}/${habit.targetValue} ${habit.unit} '
                            '• pukul ${_formatLoggedTime(habit.loggedTime)}',
                  style: const TextStyle(
                    color: Colors.blueGrey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: const Color(0xFFE8EDD5),
                    color: _olive,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          OutlinedButton(
            onPressed: _actionInProgress
                ? null
                : () => _showProgressDialog(habit),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFF6F7EE),
              foregroundColor: _olive,
              side: const BorderSide(color: Color(0xFFDDE2D8)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Tambah', style: TextStyle(fontSize: 12)),
          ),
          IconButton(
            tooltip: habit.isCompleted ? 'Batalkan selesai' : 'Tandai selesai',
            onPressed: _actionInProgress
                ? null
                : () => _runAction(
                    () => _service!.toggleHabit(habit.id, date: _selectedDate),
                    'Status kebiasaan diperbarui.',
                  ),
            icon: Icon(
              habit.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: habit.isCompleted ? const Color(0xFF8FA43D) : Colors.grey,
            ),
          ),
          IconButton(
            tooltip: 'Hapus kebiasaan',
            onPressed: _actionInProgress ? null : () => _deleteHabit(habit),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  Widget _buildHydrationCard(HydrationSummary hydration) {
    final progress = (hydration.progressPercent.clamp(0, 100) / 100).toDouble();
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFDDE2D8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hidrasi harian',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${hydration.amountMl} ml',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Center(child: _BottleIllustration(progress: progress)),
            const SizedBox(height: 8),
            if (!hydration.targetReached)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'Sisa ${hydration.remainingMl} ml',
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
              ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (hydration.targetReached)
                  const Chip(label: Text('✓ Target tercapai!')),
                OutlinedButton(
                  onPressed: _actionInProgress
                      ? null
                      : () => _runAction(
                          () => _service!.addHydration(
                            250,
                            date: _selectedDate,
                          ),
                          '250 ml hidrasi ditambahkan.',
                        ),
                  child: const Text('+250 ml'),
                ),
                OutlinedButton(
                  onPressed: _actionInProgress
                      ? null
                      : () => _runAction(
                          () => _service!.addHydration(
                            500,
                            date: _selectedDate,
                          ),
                          '500 ml hidrasi ditambahkan.',
                        ),
                  child: const Text('+500 ml'),
                ),
                OutlinedButton(
                  onPressed: _actionInProgress ? null : _showHydrationDialog,
                  child: const Text('+ Catat'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepCard(SleepSummary sleep) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFDDE2D8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Kualitas tidur',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Pengaturan & Catat Tidur',
                  onPressed: _actionInProgress ? null : _showSleepDialog,
                  icon: const Icon(Icons.more_horiz, color: Colors.blueGrey),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              '7 malam terakhir',
              style: TextStyle(color: Colors.blueGrey),
            ),
            const SizedBox(height: 8),
            Text(
              sleep.lastNight,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            if (sleep.bars.isNotEmpty) _buildSleepBars(sleep.bars),
            const SizedBox(height: 14),
            Text(
              'Target ${sleep.target}',
              style: const TextStyle(color: Colors.blueGrey),
            ),
            const SizedBox(height: 6),
            Text(
              sleep.status.isEmpty ? '-' : sleep.status,
              style: const TextStyle(
                color: _olive,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsistencyCard(List<WeeklyConsistency> consistency) {
    if (consistency.isEmpty) return const SizedBox.shrink();
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFDDE2D8)),
      ),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: consistency.map((item) {
                final fraction = (item.percent.clamp(0, 100) / 100).toDouble();
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${item.percent}%',
                          style: const TextStyle(fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 88,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F2E8),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: FractionallySizedBox(
                            heightFactor: fraction > 0 ? fraction : 0.03,
                            widthFactor: 1,
                            child: Container(
                              decoration: BoxDecoration(
                                color: item.isCurrent
                                    ? _olive
                                    : const Color(0xFFD7E0AE),
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.dayName,
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  String _formatLoggedTime(String raw) {
    final trimmed = raw.trim();
    final match = RegExp(r'^(\d{2})[:.](\d{2})').firstMatch(trimmed);
    if (match != null) {
      return '${match.group(1)}.${match.group(2)}';
    }
    return trimmed;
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

  Future<void> _showAddHabitDialog() async {
    final result = await showDialog<List<Object>>(
      context: context,
      builder: (context) => const _AddHabitDialog(),
    );
    if (result == null || !mounted) return;
    final targetValue = int.tryParse((result[2] as String).trim());
    if ((result[0] as String).trim().isEmpty ||
        targetValue == null ||
        targetValue < 1) {
      _showMessage('Judul kebiasaan dan target harus diisi dengan benar.');
      return;
    }
    await _runAction(
      () => _service!.addHabit(
        title: (result[0] as String).trim(),
        category: result[1] as String,
        targetValue: targetValue,
        unit: (result[3] as String).trim().isEmpty
            ? 'kali'
            : (result[3] as String).trim(),
      ),
      'Kebiasaan berhasil ditambahkan.',
    );
  }

  Future<void> _showProgressDialog(HabitEntry habit) async {
    final value = await showDialog<int>(
      context: context,
      builder: (context) => _NumberInputDialog(
        title: 'Tambah progress kebiasaan',
        subtitle: 'Masukkan progress yang baru saja kamu lakukan.',
        labelText: 'Tambahan progress (${habit.unit})',
        initialValue: '1',
        confirmLabel: 'Tambah',
      ),
    );
    if (value == null || value < 1 || !mounted) return;
    await _runAction(
      () => _service!.addHabitProgress(habit.id, value, date: _selectedDate),
      'Progress kebiasaan diperbarui.',
    );
  }

  Future<void> _showHydrationDialog() async {
    final value = await showDialog<int>(
      context: context,
      builder: (context) => const _NumberInputDialog(
        title: 'Catat hidrasi',
        labelText: 'Jumlah air (ml)',
        initialValue: '250',
      ),
    );
    if (value == null || value < 1 || !mounted) return;
    await _runAction(
      () => _service!.addHydration(value, date: _selectedDate),
      '$value ml hidrasi ditambahkan.',
    );
  }

  Future<void> _showSleepDialog() async {
    final sleep = _dashboard?.summary.sleep;
    final initialTarget = sleep != null && sleep.targetHours > 0
        ? (sleep.targetHours == sleep.targetHours.roundToDouble()
              ? sleep.targetHours.toInt().toString()
              : sleep.targetHours.toString())
        : '7.5';
    final initialHours = sleep != null && sleep.durationMinutes > 0
        ? '${sleep.durationMinutes ~/ 60}'
        : '7';
    final initialMinutes = sleep != null && sleep.durationMinutes > 0
        ? '${sleep.durationMinutes % 60}'
        : '30';
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => _SleepDialog(
        initialTarget: initialTarget,
        initialHours: initialHours,
        initialMinutes: initialMinutes,
      ),
    );
    if (result == null || !mounted) return;
    final targetHours = double.tryParse(result[0].trim().replaceAll(',', '.'));
    final sleepHours = int.tryParse(result[1].trim());
    final sleepMinutes = int.tryParse(result[2].trim());
    if (targetHours == null ||
        sleepHours == null ||
        sleepMinutes == null ||
        targetHours < 1 ||
        targetHours > 24 ||
        sleepHours < 0 ||
        sleepHours > 23 ||
        sleepMinutes < 0 ||
        sleepMinutes > 59) {
      _showMessage('Durasi tidur tidak valid.');
      return;
    }
    await _runAction(
      () => _service!.saveSleep(
        targetHours: targetHours,
        sleepHours: sleepHours,
        sleepMinutes: sleepMinutes,
        date: _selectedDate,
      ),
      'Catatan tidur berhasil disimpan.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildSleepBars(List<SleepBar> bars) {
    return SizedBox(
      height: 82,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: bars.map((bar) {
          final height = 12 + bar.heightPercent.clamp(0, 100) * 0.52;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: height.toDouble(),
                    decoration: BoxDecoration(
                      color: bar.isLatest ? _olive : const Color(0xFFE8EDD0),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(bar.dayInitial, style: const TextStyle(fontSize: 10)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _deleteHabit(HabitEntry habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus kebiasaan?'),
        content: Text('Kebiasaan “${habit.title}” akan diarsipkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runAction(
      () => _service!.deleteHabit(habit.id),
      'Kebiasaan berhasil diarsipkan.',
    );
  }

  Future<void> _showFocusTargetDialog() async {
    final currentTarget = _dashboard?.summary.targetFocusMinutes ?? 180;
    final value = await showDialog<int>(
      context: context,
      builder: (context) => _NumberInputDialog(
        title: 'Pengaturan waktu fokus',
        labelText: 'Target waktu fokus (menit)',
        initialValue: '$currentTarget',
      ),
    );
    if (value == null || value < 0 || !mounted) return;
    await _runAction(
      () => _service!.setFocusTarget(value, date: _selectedDate),
      'Target waktu fokus berhasil disimpan.',
    );
  }

  Future<void> _showFocusDialog() async {
    final value = await showDialog<int>(
      context: context,
      builder: (context) => const _NumberInputDialog(
        title: 'Tambah waktu fokus',
        labelText: 'Durasi (menit)',
        initialValue: '30',
      ),
    );
    if (value == null || value < 1 || !mounted) return;
    await _runAction(
      () => _service!.addFocusTime(value, date: _selectedDate),
      'Waktu fokus berhasil ditambahkan.',
    );
  }
}

class _AddHabitDialog extends StatefulWidget {
  const _AddHabitDialog();

  @override
  State<_AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<_AddHabitDialog> {
  final _title = TextEditingController();
  final _target = TextEditingController(text: '1');
  final _unit = TextEditingController(text: 'kali');
  String _category = 'exercise';

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah kebiasaan baru'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Judul kebiasaan'),
            ),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: const [
                DropdownMenuItem(value: 'water', child: Text('Hidrasi')),
                DropdownMenuItem(value: 'food', child: Text('Pola makan')),
                DropdownMenuItem(value: 'exercise', child: Text('Olahraga')),
                DropdownMenuItem(
                  value: 'sleep',
                  child: Text('Kualitas tidur'),
                ),
                DropdownMenuItem(
                  value: 'mindfulness',
                  child: Text('Mindfulness'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            TextField(
              controller: _target,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target'),
            ),
            TextField(
              controller: _unit,
              decoration: const InputDecoration(labelText: 'Satuan'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            [_title.text, _category, _target.text, _unit.text],
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _NumberInputDialog extends StatefulWidget {
  const _NumberInputDialog({
    required this.title,
    required this.labelText,
    required this.initialValue,
    this.subtitle,
    this.confirmLabel = 'Simpan',
  });

  final String title;
  final String labelText;
  final String initialValue;
  final String? subtitle;
  final String confirmLabel;

  @override
  State<_NumberInputDialog> createState() => _NumberInputDialogState();
}

class _NumberInputDialogState extends State<_NumberInputDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.subtitle != null) ...[
              Text(
                widget.subtitle!,
                style: const TextStyle(fontSize: 13, color: Colors.blueGrey),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: widget.labelText),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, int.tryParse(_controller.text.trim())),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

class _SleepDialog extends StatefulWidget {
  const _SleepDialog({
    required this.initialTarget,
    required this.initialHours,
    required this.initialMinutes,
  });

  final String initialTarget;
  final String initialHours;
  final String initialMinutes;

  @override
  State<_SleepDialog> createState() => _SleepDialogState();
}

class _SleepDialogState extends State<_SleepDialog> {
  late final TextEditingController _target = TextEditingController(
    text: widget.initialTarget,
  );
  late final TextEditingController _hours = TextEditingController(
    text: widget.initialHours,
  );
  late final TextEditingController _minutes = TextEditingController(
    text: widget.initialMinutes,
  );

  @override
  void dispose() {
    _target.dispose();
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catat tidur'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _target,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Target (jam)'),
            ),
            TextField(
              controller: _hours,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Durasi jam'),
            ),
            TextField(
              controller: _minutes,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Durasi menit'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            [_target.text, _hours.text, _minutes.text],
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _BottleIllustration extends StatelessWidget {
  const _BottleIllustration({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    const border = Color(0xFFD6B84C);
    const liquid = Color(0xFFF3DF83);
    return SizedBox(
      width: 92,
      height: 158,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 28),
            width: 78,
            height: 130,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8D9),
              border: Border.all(color: border, width: 3),
              borderRadius: BorderRadius.circular(24),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  FractionallySizedBox(
                    heightFactor: progress,
                    widthFactor: 1,
                    child: Container(color: liquid.withValues(alpha: 0.75)),
                  ),
                  Container(
                    height: 26,
                    width: double.infinity,
                    alignment: Alignment.center,
                    color: const Color(0xFFD4B945),
                    child: const Text(
                      'KoSehat',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 34,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE995),
              border: Border.all(color: border, width: 3),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 2),
            width: 28,
            height: 14,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE995),
              border: Border.all(color: border, width: 2),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
    this.progress,
    this.badgeText,
    this.onSettingsPressed,
    this.settingsTooltip,
    this.actionLabel,
    this.onActionPressed,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;
  final double? progress;
  final String? badgeText;
  final VoidCallback? onSettingsPressed;
  final String? settingsTooltip;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFDDE2D8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF579C91)),
                const Spacer(),
                if (onSettingsPressed != null)
                  IconButton(
                    tooltip: settingsTooltip,
                    onPressed: onSettingsPressed,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.more_horiz,
                      color: Colors.blueGrey,
                      size: 20,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (progress != null) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: const Color(0xFFE8EDD5),
                  color: const Color(0xFF3F4A17),
                ),
              ),
            ],
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
              ),
            ],
            if (badgeText != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EA),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeText!,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E7E34),
                  ),
                ),
              ),
            ],
            if (actionLabel != null && onActionPressed != null) ...[
              const Spacer(),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: onActionPressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF3F4A17),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    actionLabel!,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
