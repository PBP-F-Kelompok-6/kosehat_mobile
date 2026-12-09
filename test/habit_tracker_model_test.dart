import 'package:flutter_test/flutter_test.dart';
import 'package:kosehat_mobile/models/habit.dart';

void main() {
  test('parses the DRF habit summary response', () {
    final dashboard = HabitDashboard.fromJson({
      'date': '2026-12-08',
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
              'date': '2026-12-08',
              'day_initial': 'Sel',
              'duration_minutes': 444,
              'duration_str': '7j 24m',
              'height_percent': 80,
              'is_latest': true,
            },
          ],
        },
        'weekly_consistency': [],
      },
    });

    expect(dashboard.selectedDate, '2026-12-08');
    expect(dashboard.habits.single.title, 'Jalan kaki');
    expect(dashboard.habits.single.currentValue, 4000);
    expect(dashboard.habits.single.progressPercent, 50);
    expect(dashboard.summary.focusTime, '30m');
    expect(dashboard.summary.focusTarget, '3j');
    expect(dashboard.summary.hydration.amountMl, 500);
    expect(dashboard.summary.sleep.durationMinutes, 444);
    expect(dashboard.summary.sleep.lastNight, '7j 24m');
    expect(dashboard.summary.sleep.targetHours, 7.5);
    expect(dashboard.summary.sleep.status, 'sesuai');
    expect(dashboard.summary.sleep.bars.single.heightPercent, 80);
  });

  test('parses the PTS habit dashboard response', () {
    final dashboard = HabitDashboard.fromJson({
      'selected_date': '2026-12-08',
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
          'bars': [
            {
              'date': '2026-12-08',
              'day_initial': 'Sel',
              'duration_minutes': 444,
              'duration_str': '7j 24m',
              'height_percent': 80,
              'is_latest': true,
            },
          ],
        },
        'weekly_consistency': [],
      },
    });

    expect(dashboard.selectedDate, '2026-12-08');
    expect(dashboard.habits.single.title, 'Jalan kaki');
    expect(dashboard.habits.single.currentValue, 4000);
    expect(dashboard.summary.hydration.amountMl, 500);
    expect(dashboard.summary.sleep.targetHours, 7.5);
    expect(dashboard.summary.sleep.bars.single.heightPercent, 80);
  });

  test('uses safe defaults for missing optional summary data', () {
    final dashboard = HabitDashboard.fromJson({
      'selected_date': '2026-12-08',
      'habits': [],
      'summary': {},
    });

    expect(dashboard.habits, isEmpty);
    expect(dashboard.summary.total, 0);
    expect(dashboard.summary.hydration.targetMl, 0);
    expect(dashboard.summary.sleep.status, isEmpty);
    expect(dashboard.summary.sleep.bars, isEmpty);
  });
}
