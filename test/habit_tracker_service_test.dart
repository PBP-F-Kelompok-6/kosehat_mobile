import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosehat_mobile/screens/habit_tracker_page.dart';
import 'package:kosehat_mobile/services/habit_service.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

void main() {
  test('fetches the PTS dashboard with the selected date', () async {
    final request = _FakeHabitRequest();
    final service = HabitService(request);

    final dashboard = await service.fetchHabits(
      date: DateTime(2026, 12, 9),
    );

    expect(request.lastGetUrl, endsWith('/habit-tracker/api/habits/?date=2026-12-09'));
    expect(dashboard.habits.single.title, 'Jalan kaki');
    expect(dashboard.summary.hydration.amountMl, 500);
  });

  test('sends hydration data using the PTS form field', () async {
    final request = _FakeHabitRequest();
    final service = HabitService(request);

    await service.addHydration(500, date: DateTime(2026, 12, 9));

    expect(request.lastPostUrl,
        endsWith('/habit-tracker/api/hydration/add/?date=2026-12-09'));
    expect(request.lastPostData, {'amount_ml': '500'});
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

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Hidrasi'),
      300,
      scrollable: scrollable,
    );
    await tester.tap(find.text('+ Air'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(request.lastPostUrl,
        contains('/habit-tracker/api/hydration/add/'));
    expect(request.lastPostData, {'amount_ml': '500'});
  });

  testWidgets('submits the exercise habit form', (tester) async {
    final request = _FakeHabitRequest();
    await tester.pumpWidget(
      Provider<CookieRequest>.value(
        value: request,
        child: const MaterialApp(home: HabitTrackerPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Catat olahraga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(request.lastPostUrl, endsWith('/habit-tracker/api/add/'));
    expect(request.lastPostData, {
      'title': 'Olahraga ringan',
      'category': 'exercise',
      'target_value': '1',
      'unit': 'kali',
    });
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
      find.text('Hidrasi'),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Hidrasi'), findsOneWidget);
    expect(find.text('Kualitas tidur'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Konsistensi mingguan'),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Konsistensi mingguan'), findsOneWidget);
  });
}

class _FakeHabitRequest extends CookieRequest {
  dynamic getResponse = _dashboardResponse();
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
    return getResponse;
  }

  @override
  Future<dynamic> post(String url, dynamic data) async {
    lastPostUrl = url;
    lastPostData = Map<String, String>.from(data as Map);
    return {'status': true};
  }
}

Map<String, dynamic> _dashboardResponse() {
  return {
    'selected_date': '2026-12-09',
    'habits': [
      {
        'id': 7,
        'title': 'Jalan kaki',
        'category': 'exercise',
        'target_value': 8000,
        'unit': 'langkah',
        'current_value': 4000,
        'progress_percent': 50,
        'is_completed': false,
        'logged_time': '07.30',
      },
    ],
    'summary': {
      'total': 1,
      'completed': 0,
      'progress_percent': 0,
      'streak': 2,
      'best_streak': 5,
      'target_focus_minutes': 180,
      'logged_focus_minutes': 30,
      'focus_time_str': '30m',
      'target_focus_str': '3j',
      'is_target_reached': false,
      'hydration': {
        'amount_ml': 500,
        'target_ml': 2500,
        'remaining_ml': 2000,
        'progress_percent': 20,
        'target_reached': false,
      },
      'sleep': {
        'last_night_str': '7j 24m',
        'target_hours': 7.5,
        'target_str': '7.5 jam',
        'status': 'sesuai',
      },
      'weekly_consistency': [
        {
          'date': '2026-12-09',
          'day_name': 'Rab',
          'percent': 75,
          'is_current': true,
          'is_future': false,
        },
      ],
    },
  };
}
