import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosehat_mobile/screens/habit_tracker_page.dart';
import 'package:kosehat_mobile/screens/menu.dart';
import 'package:kosehat_mobile/services/habit_service.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

void main() {
  test('fetches the PTS dashboard with the selected date', () async {
    final request = _FakeHabitRequest();
    final service = HabitService(request);

    final dashboard = await service.fetchHabits(date: DateTime(2026, 12, 9));

    expect(
      request.lastGetUrl,
      endsWith('/habit-tracker/api/v1/summary/?date=2026-12-09'),
    );
    expect(dashboard.habits.single.title, 'Jalan kaki');
    expect(dashboard.summary.hydration.amountMl, 500);
  });

  test('sends hydration data to the DRF endpoint', () async {
    final request = _FakeHabitRequest();
    final service = HabitService(request);

    await service.addHydration(500, date: DateTime(2026, 12, 9));

    expect(
      request.lastPostUrl,
      endsWith('/habit-tracker/api/v1/hydration/?date=2026-12-09'),
    );
    expect(request.lastPostData, {'amount_ml': '500'});
  });

  test('archives a habit through the DRF endpoint', () async {
    final request = _FakeHabitRequest();
    final service = HabitService(request);

    await service.deleteHabit(7);

    expect(
      request.lastPostUrl,
      endsWith('/habit-tracker/api/v1/habits/7/archive/'),
    );
    expect(request.lastPostData, isEmpty);
  });

  test('sends additional focus time to the DRF endpoint', () async {
    final request = _FakeHabitRequest();
    final service = HabitService(request);

    await service.addFocusTime(30, date: DateTime(2026, 12, 9));

    expect(
      request.lastPostUrl,
      endsWith('/habit-tracker/api/v1/focus/?date=2026-12-09'),
    );
    expect(request.lastPostData, {'additional_minutes': '30'});
  });

  test('forwards DRF csrf_token fallback and rejects DRF errors', () async {
    final request = _FakeHabitRequest()..csrfToken = 'body-token-123';
    final service = HabitService(request);

    await service.addHydration(250, date: DateTime(2026, 12, 9));
    expect(request.headers['X-CSRFToken'], 'body-token-123');

    request.getResponse = {'detail': 'Authentication credentials were not provided.'};
    await expectLater(
      service.fetchHabits(date: DateTime(2026, 12, 9)),
      throwsA(
        isA<HabitApiException>().having(
          (e) => e.message,
          'message',
          'Authentication credentials were not provided.',
        ),
      ),
    );

    request.postResponse = {'title': ['Judul tidak boleh kosong.']};
    await expectLater(
      service.addHabit(title: '', category: 'exercise', targetValue: 1, unit: 'kali'),
      throwsA(
        isA<HabitApiException>().having(
          (e) => e.message,
          'message',
          'Judul tidak boleh kosong.',
        ),
      ),
    );
  });

  test('explains when the API response is not JSON', () async {
    final request = _FakeHabitRequest()..throwNonJson = true;
    final service = HabitService(request);

    await expectLater(
      service.fetchHabits(date: DateTime(2026, 12, 9)),
      throwsA(
        isA<HabitApiException>().having(
          (error) => error.message,
          'message',
          contains('response bukan JSON'),
        ),
      ),
    );
  });

  testWidgets('submits the hydration form', (tester) async {
    final request = _FakeHabitRequest();
    await tester.pumpWidget(
      Provider<CookieRequest>.value(
        value: request,
        child: const MaterialApp(home: HabitTrackerPage()),
      ),
    );
    await tester.pumpAndSettle();

    final addWaterButton = find.ancestor(
      of: find.text('+500 ml'),
      matching: find.byType(OutlinedButton),
    );
    await tester.scrollUntilVisible(
      addWaterButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(addWaterButton);
    await tester.pumpAndSettle();

    expect(request.lastPostUrl, contains('/habit-tracker/api/v1/hydration/'));
    expect(request.lastPostData, {'amount_ml': '500'});
  });

  testWidgets('submits the habit form', (tester) async {
    final request = _FakeHabitRequest();
    await tester.pumpWidget(
      Provider<CookieRequest>.value(
        value: request,
        child: const MaterialApp(home: HabitTrackerPage()),
      ),
    );
    await tester.pumpAndSettle();

    final addHabitButton = find.byTooltip('Tambah kebiasaan');
    await tester.scrollUntilVisible(
      addHabitButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(addHabitButton);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Olahraga ringan');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(request.lastPostUrl, endsWith('/habit-tracker/api/v1/habits/'));
    expect(request.lastPostData, {
      'title': 'Olahraga ringan',
      'category': 'exercise',
      'target_value': '1',
      'unit': 'kali',
    });
  });

  testWidgets('submits incremental habit progress via Tambah button', (
    tester,
  ) async {
    final request = _FakeHabitRequest();
    await tester.pumpWidget(
      Provider<CookieRequest>.value(
        value: request,
        child: const MaterialApp(home: HabitTrackerPage()),
      ),
    );
    await tester.pumpAndSettle();

    final addProgressButton = find.widgetWithText(OutlinedButton, 'Tambah');
    await tester.scrollUntilVisible(
      addProgressButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(addProgressButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '1');
    await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
    await tester.pumpAndSettle();

    expect(
      request.lastPostUrl,
      contains('/habit-tracker/api/v1/habits/7/progress/'),
    );
    expect(request.lastPostData, {'additional_value': '1'});
  });

  testWidgets('submits the sleep log form with prefilled values', (tester) async {
    final request = _FakeHabitRequest();
    await tester.pumpWidget(
      Provider<CookieRequest>.value(
        value: request,
        child: const MaterialApp(home: HabitTrackerPage()),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    final sleepSettings = find.byTooltip('Pengaturan & Catat Tidur');
    await tester.scrollUntilVisible(
      sleepSettings,
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();

    await tester.tap(sleepSettings);
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(request.lastPostUrl, contains('/habit-tracker/api/v1/sleep/'));
    expect(request.lastPostData, {
      'target_hours': '7.5',
      'duration_minutes': '444',
    });
  });

  testWidgets('submits focus target via settings and focus session via + Tambah', (
    tester,
  ) async {
    final request = _FakeHabitRequest();
    await tester.pumpWidget(
      Provider<CookieRequest>.value(
        value: request,
        child: const MaterialApp(home: HabitTrackerPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Pengaturan waktu fokus'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '210');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(request.lastPostUrl, contains('/habit-tracker/api/v1/focus/'));
    expect(request.lastPostData, {'focus_minutes': '210'});

    await tester.tap(find.text('+ Tambah'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '45');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(request.lastPostUrl, contains('/habit-tracker/api/v1/focus/'));
    expect(request.lastPostData, {'additional_minutes': '45'});
  });

  testWidgets('navigates to HabitTrackerPage from LeftDrawer', (tester) async {
    final request = _FakeHabitRequest();
    await tester.pumpWidget(
      Provider<CookieRequest>.value(
        value: request,
        child: const MaterialApp(home: MyHomePage()),
      ),
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Health & Habit Tracker'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HabitTrackerPage), findsOneWidget);
    expect(find.text('Jalan kaki'), findsOneWidget);
  });

  testWidgets('renders the habit dashboard response', (tester) async {
    await tester.pumpWidget(
      Provider<CookieRequest>.value(
        value: _FakeHabitRequest(),
        child: const MaterialApp(home: HabitTrackerPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kebiasaan hari ini'), findsOneWidget);
    expect(find.text('Jalan kaki'), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Hidrasi harian'),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Hidrasi harian'), findsOneWidget);
    expect(find.text('Kualitas tidur'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Konsistensi mingguan'),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Konsistensi mingguan'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(
      find.text(
        'Konsistensi kecil setiap hari membantu membentuk kebiasaan yang lebih sehat.',
      ),
      findsNothing,
    );
  });
}

class _FakeHabitRequest extends CookieRequest {
  dynamic getResponse = _dashboardResponse();
  dynamic postResponse = {'status': true};
  String? csrfToken;
  bool throwNonJson = false;
  String? lastGetUrl;
  String? lastPostUrl;
  Map<String, String>? lastPostData;

  @override
  Future<dynamic> get(String url) async {
    lastGetUrl = url;
    if (throwNonJson) {
      throw const FormatException('HTML response');
    }
    if (url.contains('/csrf/')) {
      return {if (csrfToken != null) 'csrf_token': csrfToken};
    }
    return getResponse;
  }

  @override
  Future<dynamic> post(String url, dynamic data) async {
    lastPostUrl = url;
    lastPostData = Map<String, String>.from(data as Map);
    return postResponse;
  }
}

Map<String, dynamic> _dashboardResponse() {
  return {
    'date': '2026-12-09',
    'habits': [
      {
        'id': 7,
        'title': 'Jalan kaki',
        'category': 'exercise',
        'target_value': 8000,
        'unit': 'langkah',
        'log': {
          'current_value': 4000,
          'progress_percent': 50,
          'is_completed': false,
          'logged_time': '07.30',
        },
      },
    ],
    'summary': {
      'total': 1,
      'completed': 0,
      'progress_percent': 0,
      'streak': 2,
      'best_streak': 5,
      'focus': {
        'focus_minutes': 180,
        'logged_focus_minutes': 30,
        'focus_target_reached': false,
      },
      'hydration': {
        'amount_ml': 500,
        'target_ml': 2500,
        'remaining_ml': 2000,
        'progress_percent': 20,
        'target_reached': false,
      },
      'sleep': {
        'duration_minutes': 444,
        'target_hours': 7.5,
        'target_minutes': 450,
        'sleep_status': 'sesuai',
        'bars': [
          {
            'date': '2026-12-09',
            'day_initial': 'Rab',
            'duration_minutes': 444,
            'duration_str': '7j 24m',
            'height_percent': 80,
            'is_latest': true,
          },
        ],
      },
      'weekly_consistency': [
        {
          'date': '2026-12-09',
          'day_name': 'Rab',
          'percent': 100,
          'is_current': true,
          'is_future': false,
        },
      ],
    },
  };
}
