import 'package:flutter_test/flutter_test.dart';
import 'package:kosehat_mobile/models/habit.dart';

void main() {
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
        },
        'weekly_consistency': [],
      },
    });

    expect(dashboard.selectedDate, '2026-12-08');
    expect(dashboard.habits.single.title, 'Jalan kaki');
    expect(dashboard.habits.single.currentValue, 4000);
    expect(dashboard.summary.hydration.amountMl, 500);
    expect(dashboard.summary.sleep.targetHours, 7.5);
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
  });
}
