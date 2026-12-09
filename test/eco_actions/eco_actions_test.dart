import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosehat_mobile/eco_actions/api.dart';
import 'package:kosehat_mobile/eco_actions/eco_pages.dart';
import 'package:kosehat_mobile/eco_actions/models.dart';

Map<String, dynamic> sampleEntry(DateTime day) => {
  'id': 7,
  'date': isoDate(day),
  'reusable_bottle': true,
  'save_electricity': false,
  'went_shopping': false,
  'reusable_bag': null,
  'waste_categories': ['organic', 'residual'],
  'total_points': 20,
  'points_breakdown': {
    'reusable_bottle': 10,
    'save_electricity': 0,
    'reusable_bag': 0,
    'waste_sorting': 10,
  },
};
WeeklySummary weekly(DateTime day) {
  final monday = mondayOf(day);
  return WeeklySummary.fromJson({
    'week_start': isoDate(monday),
    'week_end': isoDate(monday.add(const Duration(days: 6))),
    'total_points': 20,
    'weekly_target': 180,
    'target_reached': false,
    'check_in_count': 1,
    'daily_points': List.generate(
      7,
      (i) => {
        'date': isoDate(monday.add(Duration(days: i))),
        'points': i == 0 ? 20 : 0,
      },
    ),
  });
}

class FakeRepo implements EcoRepository {
  final entries = <EcoActionCheckIn>[];
  bool fail = false, duplicate = false;
  CheckInInput? savedInput;
  final weeks = <DateTime>[];
  Completer<WeeklySummary>? pending;
  @override
  Future<WeeklySummary> summary(DateTime week) async {
    if (fail) throw EcoApiException('Gagal memuat');
    if (pending != null) return pending!.future;
    return weekly(week);
  }

  @override
  Future<List<EcoActionCheckIn>> history(DateTime week) async {
    weeks.add(week);
    if (fail) throw EcoApiException('Gagal memuat');
    return entries.where((e) => mondayOf(e.date) == mondayOf(week)).toList();
  }

  @override
  Future<List<EcoActionCheckIn>> allHistory() async {
    if (fail) throw EcoApiException('Gagal memuat');
    return List.of(entries);
  }

  @override
  Future<EcoActionCheckIn> detail(int id) async =>
      entries.firstWhere((e) => e.id == id);
  @override
  Future<EcoActionCheckIn> save(CheckInInput input, {int? id}) async {
    if (duplicate) {
      throw EcoApiException(
        'duplikat',
        code: 'duplicate_check_in',
        existingId: 7,
      );
    }
    savedInput = input;
    final item = EcoActionCheckIn.fromJson(sampleEntry(input.date));
    entries.add(item);
    return item;
  }

  @override
  Future<void> delete(int id) async {
    entries.removeWhere((e) => e.id == id);
  }
}

class ChartRepo extends FakeRepo {
  @override
  Future<WeeklySummary> summary(DateTime week) async {
    final start = mondayOf(week);
    final values = [0, 10, 20, 30, 40, 0, 0];
    return WeeklySummary(
      start: start,
      end: start.add(const Duration(days: 6)),
      points: 100,
      target: 180,
      activeDays: 5,
      targetReached: false,
      daily: List.generate(
        7,
        (i) => DailyPoints(start.add(Duration(days: i)), values[i]),
      ),
    );
  }
}

Widget app(Widget page) => MaterialApp(home: page);
void main() {
  test('JSON parses points breakdown and weekly data', () {
    final date = DateTime(2026, 12, 1);
    final entry = EcoActionCheckIn.fromJson(sampleEntry(date));
    expect(entry.points.bottle, 10);
    expect(entry.points.electricity, 0);
    expect(entry.points.bag, 0);
    expect(entry.points.waste, 10);
    final summary = weekly(date);
    expect(summary.daily.length, 7);
    expect(summary.target, 180);
    expect(summary.activeDays, 1);
    expect(summary.start.weekday, DateTime.monday);
  });
  test('form validation enforces answers and waste and null bag', () {
    CheckInInput make({bool? shop, bool? bag, Set<String> waste = const {}}) =>
        CheckInInput(
          date: DateTime.now(),
          bottle: true,
          electricity: false,
          shopping: shop,
          bag: bag,
          waste: waste,
        );
    expect(make().validate(), isNotNull);
    expect(make(shop: true, waste: {'organic'}).validate(), isNotNull);
    expect(make(shop: false).validate(), isNull);
    expect(make(shop: false).toJson()['waste_categories'], isEmpty);
    final valid = make(shop: false, bag: true, waste: {'organic', 'residual'});
    expect(valid.validate(), isNull);
    expect(valid.toJson()['reusable_bag'], isNull);
    expect((valid.toJson()['waste_categories'] as List).length, 2);
  });
  testWidgets('overview renders loading, empty data and retry after error', (
    tester,
  ) async {
    final repo = FakeRepo()..pending = Completer<WeeklySummary>();
    await tester.pumpWidget(app(EcoOverviewPage(repository: repo)));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repo.pending!.complete(weekly(DateTime.now()));
    await tester.pumpAndSettle();
    expect(find.text('Small actions, big impact.'), findsOneWidget);
    expect(find.text('Belum ada catatan aktivitas.'), findsOneWidget);
    repo.pending = null;
    repo.fail = true;
    await tester.pumpWidget(
      app(EcoOverviewPage(key: UniqueKey(), repository: repo)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Activity'), findsOneWidget);
  });
  testWidgets('history changes week and shows empty state', (tester) async {
    final repo = FakeRepo();
    await tester.pumpWidget(app(EcoHistoryPage(repo: repo)));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan pada minggu ini.'), findsOneWidget);
    final first = repo.weeks.last;
    await tester.tap(find.text('‹ Previous'));
    await tester.pumpAndSettle();
    expect(repo.weeks.last, first.subtract(const Duration(days: 7)));
  });
  testWidgets('form validates, shows bag question and multi select', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeRepo();
    await tester.pumpWidget(app(EcoFormPage(repo: repo)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Daily Check-in'));
    await tester.pump();
    expect(
      find.text('Jawab semua pertanyaan terlebih dahulu.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Yes').at(0));
    await tester.tap(find.text('No').at(1));
    await tester.tap(find.text('Yes').at(2));
    await tester.pump();
    expect(
      find.text('Jika ya, apakah kamu membawa tas belanja sendiri?'),
      findsOneWidget,
    );
    await tester.tap(find.text('No').last);
    await tester.tap(find.text('Organik'));
    await tester.tap(find.text('Residu'));
    await tester.pump();
    await tester.tap(find.text('Submit Daily Check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Check-in Completed!'), findsOneWidget);
  });
  testWidgets('duplicate dialog retains form and opens existing edit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeRepo()..duplicate = true;
    repo.entries.add(EcoActionCheckIn.fromJson(sampleEntry(DateTime.now())));
    await tester.pumpWidget(app(EcoFormPage(repo: repo)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes').at(0));
    await tester.tap(find.text('No').at(1));
    await tester.tap(find.text('No').at(2));
    await tester.tap(find.text('Organik'));
    await tester.pump();
    await tester.tap(find.text('Submit Daily Check-in'));
    await tester.pumpAndSettle();
    expect(
      find.text("You've already checked in on this date!"),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Green Check-in 🌱'), findsOneWidget);
    await tester.tap(find.text('Submit Daily Check-in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Save Changes'), findsOneWidget);
  });
  testWidgets('overview fits a narrow phone without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(app(EcoOverviewPage(repository: FakeRepo())));
    await tester.pumpAndSettle();
    expect(find.text('Reusable Bottle'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('history deletion requires confirmation', (tester) async {
    final repo = FakeRepo();
    repo.entries.add(EcoActionCheckIn.fromJson(sampleEntry(DateTime.now())));
    await tester.pumpWidget(app(EcoHistoryPage(repo: repo)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(repo.entries.length, 1);
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(repo.entries, isEmpty);
    expect(find.text('Belum ada catatan pada minggu ini.'), findsOneWidget);
  });
  testWidgets('chart bars use fixed 40-point scale', (tester) async {
    await tester.pumpWidget(app(EcoOverviewPage(repository: ChartRepo())));
    await tester.pumpAndSettle();
    final bars = tester
        .widgetList<FractionallySizedBox>(find.byType(FractionallySizedBox))
        .where((bar) => bar.heightFactor != null)
        .toList();
    expect(bars.map((bar) => bar.heightFactor).toList(), [
      0.0,
      0.25,
      0.5,
      0.75,
      1.0,
      0.0,
      0.0,
    ]);
  });
  testWidgets('form submits without choosing waste categories', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeRepo();
    await tester.pumpWidget(app(EcoFormPage(repo: repo)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No').at(0));
    await tester.tap(find.text('No').at(1));
    await tester.tap(find.text('No').at(2));
    await tester.pump();
    await tester.tap(find.text('Submit Daily Check-in'));
    await tester.pumpAndSettle();
    expect(repo.savedInput?.toJson()['waste_categories'], isEmpty);
    expect(find.text('Check-in Completed!'), findsOneWidget);
  });
  testWidgets('overview shows at most three newest dates across weeks', (
    tester,
  ) async {
    final today = DateTime.now();
    final dates = [
      10,
      25,
      40,
      60,
    ].map((n) => today.subtract(Duration(days: n))).toList();
    final repo = FakeRepo();
    for (var count = 0; count <= dates.length; count++) {
      if (count > 0) {
        repo.entries.insert(
          0,
          EcoActionCheckIn.fromJson(sampleEntry(dates[count - 1])),
        );
      }
      await tester.pumpWidget(
        app(EcoOverviewPage(key: ValueKey(count), repository: repo)),
      );
      await tester.pumpAndSettle();
      if (count == 0) {
        expect(find.text('Belum ada catatan aktivitas.'), findsOneWidget);
      }
      for (var i = 0; i < count; i++) {
        expect(
          find.text(dateLabel(dates[i])),
          i < 3 ? findsOneWidget : findsNothing,
        );
      }
      expect(
        find.text('20 pts'),
        findsOneWidget,
      ); // current-week summary is independent
    }
  });

  testWidgets('back from history returns to overview', (tester) async {
    final repo = FakeRepo();
    await tester.pumpWidget(app(EcoOverviewPage(repository: repo)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Lihat semua →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat semua →'));
    await tester.pumpAndSettle();
    expect(find.text('Your Daily Activities'), findsOneWidget);
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);
    expect(find.text('Back to Eco Actions'), findsNothing);
    expect(tester.getCenter(find.text('Eco Actions')).dx, closeTo(400, 1));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    await tester.tapAt(const Offset(790, 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back to Eco Actions'));
    await tester.pumpAndSettle();
    expect(find.byType(EcoOverviewPage), findsOneWidget);
  });

  testWidgets(
    'dirty new form confirms back and preserves unsaved answers on cancel',
    (tester) async {
      final repo = FakeRepo();
      await tester.pumpWidget(app(EcoOverviewPage(repository: repo)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Catat Aktivitas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes').first);
      await tester.pump();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Buang perubahan?'), findsOneWidget);
      await tester.tap(find.text('Tetap di sini'));
      await tester.pumpAndSettle();
      expect(find.text('Daily Green Check-in 🌱'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Buang perubahan?'), findsOneWidget);
      await tester.tap(find.text('Buang perubahan'));
      await tester.pumpAndSettle();
      expect(find.text('Small actions, big impact.'), findsOneWidget);
    },
  );

  testWidgets('edit back returns to originating history after confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeRepo();
    repo.entries.add(EcoActionCheckIn.fromJson(sampleEntry(DateTime.now())));
    await tester.pumpWidget(app(EcoOverviewPage(repository: repo)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat semua →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Save Changes'), findsOneWidget);
    await tester.tap(find.text('No').first);
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Buang perubahan?'), findsOneWidget);
    await tester.tap(find.text('Buang perubahan'));
    await tester.pumpAndSettle();
    expect(find.text('Your Daily Activities'), findsOneWidget);
    expect(repo.entries.length, 1);
  });
  testWidgets('untouched form returns without prompting', (tester) async {
    await tester.pumpWidget(app(EcoOverviewPage(repository: FakeRepo())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Catat Aktivitas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Buang perubahan?'), findsNothing);
    expect(find.text('Small actions, big impact.'), findsOneWidget);
  });

  testWidgets('saving edited form returns to history without discard prompt', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeRepo();
    repo.entries.add(EcoActionCheckIn.fromJson(sampleEntry(DateTime.now())));
    await tester.pumpWidget(app(EcoOverviewPage(repository: repo)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat semua →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No').first);
    await tester.pump();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Buang perubahan?'), findsNothing);
    expect(find.text('Your Daily Activities'), findsOneWidget);
  });
  testWidgets('history, form and success fit a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeRepo();
    final entry = EcoActionCheckIn.fromJson(sampleEntry(DateTime.now()));
    repo.entries.add(entry);
    for (final page in [
      EcoHistoryPage(repo: repo),
      EcoFormPage(repo: repo, existing: entry),
      EcoSuccessPage(repo: repo, entry: entry),
    ]) {
      await tester.pumpWidget(app(page));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -450));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: page.runtimeType.toString(),
      );
    }
  });
}
