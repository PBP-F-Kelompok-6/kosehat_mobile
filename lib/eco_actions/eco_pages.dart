import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/widgets/left_drawer.dart';

import 'api.dart';
import 'models.dart';
import 'preview_repository.dart';

const moss = Color(0xff3f4a17),
    apple = Color(0xff8da432),
    flax = Color(0xfffde383),
    cream = Color(0xfff5f3e8),
    brown = Color(0xff493528),
    muted = Color(0xff8c8579);
const labels = [
  'Reusable Bottle',
  'Save Electricity',
  'Reusable Bag',
  'Waste Sorting',
];
const emojis = ['💧', '💡', '🛍️', '♻️'];
const weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];
String dateLabel(DateTime date) =>
    '${date.day} ${months[date.month - 1]} ${date.year}';
String errorText(Object error) =>
    error is EcoApiException ? error.message : 'Terjadi kesalahan. Coba lagi.';

class EcoCard extends StatelessWidget {
  final Widget child;
  final Color color;
  const EcoCard({super.key, required this.child, this.color = Colors.white});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xffeae7d9)),
    ),
    child: Material(color: Colors.transparent, child: child),
  );
}

class EcoButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const EcoButton(this.label, {super.key, required this.onPressed});
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: moss,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    child: Text(label),
  );
}

class EcoHeader extends StatelessWidget {
  final String eyebrow, title, subtitle;
  const EcoHeader(this.eyebrow, this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '🌿  $eyebrow',
        style: const TextStyle(
          color: moss,
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 7),
      Text(
        title,
        style: const TextStyle(
          fontFamily: 'serif',
          color: brown,
          fontSize: 30,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 15)),
    ],
  );
}

class EcoShell extends StatelessWidget {
  final Widget child;
  final bool drawerEnabled;
  final bool historyBack;
  const EcoShell({
    super.key,
    required this.child,
    this.drawerEnabled = true,
    this.historyBack = false,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    appBar: AppBar(
      centerTitle: true,
      leadingWidth: historyBack ? 112 : null,
      leading: historyBack
          ? Builder(
              builder: (context) => Row(
                children: [
                  IconButton(
                    tooltip: 'Open navigation menu',
                    icon: const Icon(Icons.menu),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                  IconButton(
                    tooltip: 'Back to Eco Actions',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ],
              ),
            )
          : null,
      title: Text(ecoPreviewEnabled ? 'Eco Actions · PREVIEW' : 'Eco Actions'),
      backgroundColor: cream,
      foregroundColor: moss,
      elevation: 0,
    ),
    drawer: drawerEnabled ? const LeftDrawer() : null,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: child,
        ),
      ),
    ),
  );
}

class ErrorPanel extends StatelessWidget {
  final String message;
  final VoidCallback retry;
  const ErrorPanel(this.message, this.retry, {super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          EcoButton('Coba lagi', onPressed: retry),
        ],
      ),
    ),
  );
}

class EcoOverviewPage extends StatefulWidget {
  final EcoRepository? repository;
  const EcoOverviewPage({super.key, this.repository});
  @override
  State<EcoOverviewPage> createState() => _EcoOverviewPageState();
}

class _EcoOverviewPageState extends State<EcoOverviewPage> {
  late EcoRepository repo;
  bool initialized = false;
  bool loading = true;
  String? error;
  WeeklySummary? summary;
  List<EcoActionCheckIn> history = [];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      initialized = true;
      repo =
          widget.repository ??
          (ecoPreviewEnabled
              ? sharedPreviewEcoRepository
              : CookieEcoRepository(context.read<CookieRequest>()));
      load();
    }
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final week = DateTime.now();
      final values = await Future.wait([repo.summary(week), repo.allHistory()]);
      if (!mounted) return;
      setState(() {
        summary = values[0] as WeeklySummary;
        history = (values[1] as List<EcoActionCheckIn>).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          error = errorText(e);
          loading = false;
        });
      }
    }
  }

  Future<void> open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) load();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const EcoShell(
        child: Center(child: CircularProgressIndicator(color: moss)),
      );
    }
    if (error != null) return EcoShell(child: ErrorPanel(error!, load));
    final s = summary!;
    final today = isoDate(DateTime.now());
    EcoActionCheckIn? current;
    for (final entry in history) {
      if (isoDate(entry.date) == today) {
        current = entry;
        break;
      }
    }
    final item = current;
    final cards = [
      _activity(
        0,
        item?.points.bottle,
        item == null
            ? 'Belum dicatat'
            : item.bottle
            ? 'Sudah dicatat'
            : 'Tidak dilakukan',
      ),
      _activity(
        1,
        item?.points.electricity,
        item == null
            ? 'Belum dicatat'
            : item.electricity
            ? 'Sudah dicatat'
            : 'Tidak dilakukan',
      ),
      _activity(
        2,
        item?.points.bag,
        item == null
            ? 'Belum dicatat'
            : !item.shopping
            ? 'Tidak berlaku'
            : item.bag == true
            ? 'Sudah dicatat'
            : 'Tidak dilakukan',
      ),
      _activity(
        3,
        item?.points.waste,
        item == null
            ? 'Belum dicatat'
            : item.waste.isNotEmpty
            ? 'Sudah dicatat'
            : 'Tidak dilakukan',
      ),
    ];
    final left = Column(
      children: [
        EcoCard(
          color: moss,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR ECO POINTS THIS WEEK',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 18,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${s.points} pts',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                    ),
                  ),
                  Text(
                    '${s.activeDays} hari aktif',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: s.target > 0
                      ? (s.points / s.target).clamp(0.0, 1.0)
                      : 0,
                  minHeight: 10,
                  backgroundColor: Colors.white24,
                  color: flax,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${s.points} dari ${s.target} poin target mingguan',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        EcoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Today's Eco Actions",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  Text(
                    dateLabel(DateTime.now()),
                    style: const TextStyle(color: moss),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (_, c) => GridView.count(
                  crossAxisCount: c.maxWidth < 200 ? 1 : 2,
                  childAspectRatio:
                      (c.maxWidth < 200 ? c.maxWidth : (c.maxWidth - 10) / 2) /
                      112,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: cards,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final right = Column(
      children: [
        EcoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Weekly Activity',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
              const Text('Monday – Sunday', style: TextStyle(color: muted)),
              const SizedBox(height: 14),
              SizedBox(
                height: 165,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: s.daily.map((d) {
                    final ratio = (d.points / 40).clamp(0.0, 1.0);
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${d.points}',
                            style: const TextStyle(fontSize: 11, color: moss),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 95,
                            width: 24,
                            alignment: Alignment.bottomCenter,
                            decoration: BoxDecoration(
                              color: cream,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: FractionallySizedBox(
                              heightFactor: ratio,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: moss,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            weekdays[d.date.weekday - 1],
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        EcoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daily Activity History',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  TextButton(
                    onPressed: () => open(EcoHistoryPage(repo: repo)),
                    child: const Text(
                      'Lihat semua →',
                      style: TextStyle(color: moss),
                    ),
                  ),
                ],
              ),
              if (history.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Belum ada catatan aktivitas.',
                    style: TextStyle(color: muted),
                  ),
                ),
              ...history
                  .take(3)
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(child: Text(dateLabel(e.date))),
                          Text(
                            '+${e.totalPoints} pts',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: moss,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
    return EcoShell(
      child: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Wrap(
              runSpacing: 16,
              spacing: 24,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const EcoHeader(
                  'ECO ACTIONS',
                  'Small actions, big impact.',
                  'Setiap langkah kecil berarti untuk lingkungan yang lebih baik.',
                ),
                EcoButton(
                  '+ Catat Aktivitas',
                  onPressed: () => open(EcoFormPage(repo: repo)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (_, constraints) => constraints.maxWidth >= 800
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: left),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: right),
                      ],
                    )
                  : Column(children: [left, const SizedBox(height: 16), right]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _activity(int index, int? points, String status) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: cream,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emojis[index], style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                labels[index],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              Text(
                points == null ? '—' : '+$points pts',
                style: const TextStyle(
                  color: moss,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: status == 'Sudah dicatat'
                      ? const Color(0xffd6edd2)
                      : status == 'Tidak berlaku'
                      ? const Color(0xfff8e9b3)
                      : const Color(0xffe9e7e2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: status == 'Sudah dicatat' ? moss : brown,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class EcoHistoryPage extends StatefulWidget {
  final EcoRepository repo;
  final DateTime? initialWeek;
  const EcoHistoryPage({super.key, required this.repo, this.initialWeek});
  @override
  State<EcoHistoryPage> createState() => _EcoHistoryPageState();
}

class _EcoHistoryPageState extends State<EcoHistoryPage> {
  late DateTime week;
  List<EcoActionCheckIn> entries = [];
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    week = mondayOf(widget.initialWeek ?? DateTime.now());
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await widget.repo.history(week);
      if (mounted) {
        setState(() {
          entries = result;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = errorText(e);
          loading = false;
        });
      }
    }
  }

  Future<void> remove(EcoActionCheckIn entry) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus check-in?'),
        content: Text('Hapus catatan ${dateLabel(entry.date)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() {
      loading = true;
    });
    try {
      await widget.repo.delete(entry.id);
      if (mounted) await load();
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          error = errorText(e);
        });
      }
    }
  }

  Future<void> edit(EcoActionCheckIn entry) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EcoFormPage(repo: widget.repo, existing: entry),
      ),
    );
    if (mounted) load();
  }

  @override
  Widget build(BuildContext context) => EcoShell(
    historyBack: true,
    child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const EcoHeader(
          'ECO ACTIONS / HISTORY',
          'Your Daily Activities',
          'Lihat dan kelola catatan aktivitas ramah lingkunganmu.',
        ),
        const SizedBox(height: 24),
        EcoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Weekly History',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  if (isoDate(week) == isoDate(mondayOf(DateTime.now())))
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffd6edd2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'This Week',
                        style: TextStyle(color: moss),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final previous = TextButton(
                    onPressed: loading
                        ? null
                        : () {
                            setState(
                              () =>
                                  week = week.subtract(const Duration(days: 7)),
                            );
                            load();
                          },
                    child: const Text(
                      '‹ Previous',
                      style: TextStyle(color: moss),
                    ),
                  );
                  final next = TextButton(
                    onPressed: loading
                        ? null
                        : () {
                            setState(
                              () => week = week.add(const Duration(days: 7)),
                            );
                            load();
                          },
                    child: const Text('Next ›', style: TextStyle(color: moss)),
                  );
                  final range = Text(
                    '${dateLabel(week)} – ${dateLabel(week.add(const Duration(days: 6)))}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: brown,
                    ),
                  );
                  if (constraints.maxWidth < 320) {
                    return Column(
                      children: [
                        range,
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          children: [previous, next],
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      previous,
                      Expanded(child: range),
                      next,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(color: moss),
            ),
          )
        else if (error != null)
          ErrorPanel(error!, load)
        else if (entries.isEmpty)
          const EcoCard(
            child: Center(
              child: Text(
                'Belum ada catatan pada minggu ini.',
                style: TextStyle(color: muted),
              ),
            ),
          )
        else
          ...entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EcoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dateLabel(entry.date),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: brown,
                            ),
                          ),
                        ),
                        Text(
                          '+${entry.totalPoints} pts',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: moss,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Completed activities',
                      style: TextStyle(color: muted),
                    ),
                    ...List.generate(
                      4,
                      (i) =>
                          [
                            entry.bottle,
                            entry.electricity,
                            entry.shopping && entry.bag == true,
                            entry.waste.isNotEmpty,
                          ][i]
                          ? Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text('${emojis[i]}  ${labels[i]}'),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        children: [
                          TextButton.icon(
                            onPressed: () => edit(entry),
                            icon: const Icon(Icons.edit_outlined, color: moss),
                            label: const Text(
                              'Edit',
                              style: TextStyle(color: moss),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => remove(entry),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            label: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.red),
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
      ],
    ),
  );
}

class EcoFormPage extends StatefulWidget {
  final EcoRepository repo;
  final EcoActionCheckIn? existing;
  const EcoFormPage({super.key, required this.repo, this.existing});
  @override
  State<EcoFormPage> createState() => _EcoFormPageState();
}

class _EcoFormPageState extends State<EcoFormPage> {
  late DateTime date;
  bool? bottle, electricity, shopping, bag;
  final Set<String> waste = {};
  bool saving = false;
  String? error;
  late String initialDate;
  bool? initialBottle, initialElectricity, initialShopping, initialBag;
  late Set<String> initialWaste;
  bool get isDirty =>
      isoDate(date) != initialDate ||
      bottle != initialBottle ||
      electricity != initialElectricity ||
      shopping != initialShopping ||
      bag != initialBag ||
      !setEquals(waste, initialWaste);
  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    date = e?.date ?? DateTime.now();
    bottle = e?.bottle;
    electricity = e?.electricity;
    shopping = e?.shopping;
    bag = e?.bag;
    if (e != null) waste.addAll(e.waste);
    initialDate = isoDate(date);
    initialBottle = bottle;
    initialElectricity = electricity;
    initialShopping = shopping;
    initialBag = bag;
    initialWaste = Set.of(waste);
  }

  Future<void> requestBack() async {
    if (saving) return;
    if (isDirty) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Buang perubahan?'),
          content: const Text('Jawaban yang belum disimpan akan hilang.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Tetap di sini'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Buang perubahan'),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    if (mounted) Navigator.pop(context);
  }

  CheckInInput get input => CheckInInput(
    date: date,
    bottle: bottle,
    electricity: electricity,
    shopping: shopping,
    bag: bag,
    waste: waste,
  );
  Future<void> submit() async {
    final validation = input.validate();
    if (validation != null) {
      setState(() => error = validation);
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final saved = await widget.repo.save(input, id: widget.existing?.id);
      if (!mounted) return;
      if (widget.existing != null) {
        Navigator.pop(context, true);
        return;
      }
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => EcoSuccessPage(repo: widget.repo, entry: saved),
        ),
      );
    } on EcoApiException catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      if (e.code == 'duplicate_check_in' && e.existingId != null) {
        await duplicate(e.existingId!);
      } else {
        setState(() => error = e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = errorText(e);
        });
      }
    }
  }

  Future<void> duplicate(int id) async {
    final edit = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("You've already checked in on this date!"),
        content: const Text(
          'Kamu sudah memiliki catatan aktivitas pada tanggal tersebut. Kamu bisa mengedit catatan yang sudah ada.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Edit Check-in'),
          ),
        ],
      ),
    );
    if (edit != true || !mounted) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final existing = await widget.repo.detail(id);
      if (!mounted) return;
      setState(() => saving = false);
      final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => EcoFormPage(repo: widget.repo, existing: existing),
        ),
      );
      if (mounted && changed == true) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = errorText(e);
        });
      }
    }
  }

  Widget choice(bool? value, ValueChanged<bool> set) => Row(
    children: [
      for (final v in [true, false])
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: v ? 8 : 0),
            child: OutlinedButton(
              onPressed: saving ? null : () => setState(() => set(v)),
              style: OutlinedButton.styleFrom(
                backgroundColor: value == v ? const Color(0xffdce8a2) : cream,
                foregroundColor: brown,
                side: BorderSide(
                  color: value == v ? apple : Colors.transparent,
                ),
              ),
              child: Text(v ? 'Yes' : 'No'),
            ),
          ),
        ),
    ],
  );
  Widget question(
    String title,
    String text,
    bool? value,
    ValueChanged<bool> set,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      const SizedBox(height: 6),
      Text(text, style: const TextStyle(color: muted)),
      const SizedBox(height: 8),
      choice(value, set),
      const SizedBox(height: 18),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final first = EcoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          question(
            '01. 💧 Reusable Bottle',
            'Apakah kamu membawa botol minum sendiri?',
            bottle,
            (v) => bottle = v,
          ),
          question(
            '02. 💡 Save Electricity',
            'Apakah kamu mematikan perangkat listrik saat tidak digunakan?',
            electricity,
            (v) => electricity = v,
          ),
          question(
            '03. 🛍️ Reusable Shopping Bag',
            'Apakah kamu berbelanja hari ini?',
            shopping,
            (v) {
              shopping = v;
              if (!v) bag = null;
            },
          ),
          if (shopping == true)
            question(
              'Tas belanja',
              'Jika ya, apakah kamu membawa tas belanja sendiri?',
              bag,
              (v) => bag = v,
            ),
        ],
      ),
    );
    final second = EcoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '04. ♻️ Waste Sorting',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          const Text(
            'Jenis sampah apa yang berhasil kamu pilah hari ini?',
            style: TextStyle(color: muted),
          ),
          for (final item in {
            'organic': 'Organik',
            'recyclable': 'Anorganik yang dapat didaur ulang',
            'residual': 'Residu',
          }.entries)
            CheckboxListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              controlAffinity: ListTileControlAffinity.leading,
              tileColor: cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              activeColor: apple,
              title: Text(item.value),
              value: waste.contains(item.key),
              onChanged: saving
                  ? null
                  : (v) => setState(() {
                      if (v == true) {
                        waste.add(item.key);
                      } else {
                        waste.remove(item.key);
                      }
                    }),
            ),
          const Text(
            'Kamu bisa memilih lebih dari satu kategori. Kosongkan jika tidak memilah sampah hari ini.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 18),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(error!, style: const TextStyle(color: Colors.red)),
            ),
          SizedBox(
            width: double.infinity,
            child: EcoButton(
              saving
                  ? 'Menyimpan…'
                  : isEdit
                  ? 'Save Changes'
                  : 'Submit Daily Check-in',
              onPressed: saving ? null : submit,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Poin akan dihitung setelah check-in berhasil disimpan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
    return PopScope(
      canPop: !saving && !isDirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) requestBack();
      },
      child: EcoShell(
        drawerEnabled: false,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            EcoHeader(
              isEdit
                  ? 'ECO ACTIONS / EDIT CHECK-IN'
                  : 'ECO ACTIONS / NEW CHECK-IN',
              isEdit ? 'Edit Green Check-in 🌱' : 'Daily Green Check-in 🌱',
              'Catat kebiasaan ramah lingkunganmu hari ini.',
            ),
            const SizedBox(height: 20),
            EcoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CHECK-IN DATE',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed: saving
                        ? null
                        : () async {
                            final selected = await showDatePicker(
                              context: context,
                              initialDate: date,
                              firstDate: DateTime(1900),
                              lastDate: DateUtilsOnly.date(DateTime.now()),
                            );
                            if (selected != null && mounted) {
                              setState(() => date = selected);
                            }
                          },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(dateLabel(date)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (_, c) => c.maxWidth >= 700
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: first),
                        const SizedBox(width: 16),
                        Expanded(child: second),
                      ],
                    )
                  : Column(
                      children: [first, const SizedBox(height: 16), second],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class EcoSuccessPage extends StatefulWidget {
  final EcoRepository repo;
  final EcoActionCheckIn entry;
  const EcoSuccessPage({super.key, required this.repo, required this.entry});
  @override
  State<EcoSuccessPage> createState() => _EcoSuccessPageState();
}

class _EcoSuccessPageState extends State<EcoSuccessPage> {
  WeeklySummary? weekly;
  String? error;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await widget.repo.summary(widget.entry.date);
      if (mounted) {
        setState(() {
          weekly = result;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = errorText(e);
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final points = [
      e.points.bottle,
      e.points.electricity,
      e.points.bag,
      e.points.waste,
    ];
    return EcoShell(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          EcoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.check_circle, size: 70, color: apple),
                const SizedBox(height: 10),
                const Text(
                  'Check-in Completed!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'serif',
                    color: brown,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Terima kasih sudah melakukan aksi kecil untuk lingkungan pada ${dateLabel(e.date)} 🌱',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted),
                ),
                const SizedBox(height: 16),
                Text(
                  '+${e.totalPoints} Points',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: moss,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isoDate(e.date) == isoDate(DateTime.now())
                      ? 'Points earned today.'
                      : 'Points earned on ${dateLabel(e.date)}.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted),
                ),
                const Divider(height: 32),
                const Text(
                  'Your completed Activities',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Text('${emojis[i]}  '),
                        Expanded(child: Text(labels[i])),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: points[i] > 0
                                ? const Color(0xffd6edd2)
                                : const Color(0xffe9e7e2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '+${points[i]} pts',
                            style: const TextStyle(
                              color: moss,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cream,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR WEEKLY TOTAL',
                        style: TextStyle(
                          color: moss,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      if (loading)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: CircularProgressIndicator(color: moss),
                        )
                      else if (error != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(error!),
                            TextButton(
                              onPressed: load,
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        )
                      else ...[
                        Text(
                          '${weekly!.points} pts',
                          style: const TextStyle(
                            fontSize: 22,
                            color: moss,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${dateLabel(weekly!.start)} – ${dateLabel(weekly!.end)}',
                          style: const TextStyle(color: muted),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                EcoButton(
                  'Back to Eco Actions',
                  onPressed: () => Navigator.pop(context),
                ),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EcoHistoryPage(
                        repo: widget.repo,
                        initialWeek: e.date,
                      ),
                    ),
                  ),
                  child: const Text(
                    'View Activity History',
                    style: TextStyle(color: moss),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
