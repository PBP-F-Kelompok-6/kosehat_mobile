class HabitEntry {
  const HabitEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.targetValue,
    required this.unit,
    required this.currentValue,
    required this.progressPercent,
    required this.isCompleted,
    required this.loggedTime,
  });

  final int id;
  final String title;
  final String category;
  final int targetValue;
  final String unit;
  final int currentValue;
  final int progressPercent;
  final bool isCompleted;
  final String loggedTime;

  factory HabitEntry.fromJson(Map<String, dynamic> json) {
    return HabitEntry(
      id: _asInt(json['id']),
      title: _asString(json['title']),
      category: _asString(json['category']),
      targetValue: _asInt(json['target_value']),
      unit: _asString(json['unit']),
      currentValue: _asInt(json['current_value']),
      progressPercent: _asInt(json['progress_percent']),
      isCompleted: _asBool(json['is_completed']),
      loggedTime: _asString(json['logged_time']),
    );
  }
}

class HabitSummary {
  const HabitSummary({
    required this.total,
    required this.completed,
    required this.progressPercent,
    required this.streak,
    required this.bestStreak,
    required this.targetFocusMinutes,
    required this.loggedFocusMinutes,
    required this.focusTime,
    required this.focusTarget,
    required this.isTargetReached,
    required this.hydration,
    required this.sleep,
    required this.weeklyConsistency,
  });

  final int total;
  final int completed;
  final int progressPercent;
  final int streak;
  final int bestStreak;
  final int targetFocusMinutes;
  final int loggedFocusMinutes;
  final String focusTime;
  final String focusTarget;
  final bool isTargetReached;
  final HydrationSummary hydration;
  final SleepSummary sleep;
  final List<WeeklyConsistency> weeklyConsistency;

  factory HabitSummary.fromJson(Map<String, dynamic> json) {
    final hydrationJson = _asMap(json['hydration']);
    final sleepJson = _asMap(json['sleep']);
    final consistencyJson = json['weekly_consistency'];

    return HabitSummary(
      total: _asInt(json['total']),
      completed: _asInt(json['completed']),
      progressPercent: _asInt(json['progress_percent']),
      streak: _asInt(json['streak']),
      bestStreak: _asInt(json['best_streak']),
      targetFocusMinutes: _asInt(json['target_focus_minutes']),
      loggedFocusMinutes: _asInt(json['logged_focus_minutes']),
      focusTime: _asString(json['focus_time_str']),
      focusTarget: _asString(json['target_focus_str']),
      isTargetReached: _asBool(json['is_target_reached']),
      hydration: HydrationSummary.fromJson(hydrationJson),
      sleep: SleepSummary.fromJson(sleepJson),
      weeklyConsistency: consistencyJson is List
          ? consistencyJson
              .whereType<Map>()
              .map((item) => WeeklyConsistency.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList()
          : const [],
    );
  }
}

class HydrationSummary {
  const HydrationSummary({
    required this.amountMl,
    required this.targetMl,
    required this.remainingMl,
    required this.progressPercent,
    required this.targetReached,
  });

  final int amountMl;
  final int targetMl;
  final int remainingMl;
  final int progressPercent;
  final bool targetReached;

  factory HydrationSummary.fromJson(Map<String, dynamic> json) {
    return HydrationSummary(
      amountMl: _asInt(json['amount_ml']),
      targetMl: _asInt(json['target_ml']),
      remainingMl: _asInt(json['remaining_ml']),
      progressPercent: _asInt(json['progress_percent']),
      targetReached: _asBool(json['target_reached']),
    );
  }
}

class SleepSummary {
  const SleepSummary({
    required this.lastNight,
    required this.targetHours,
    required this.target,
    required this.status,
  });

  final String lastNight;
  final double targetHours;
  final String target;
  final String status;

  factory SleepSummary.fromJson(Map<String, dynamic> json) {
    return SleepSummary(
      lastNight: _asString(json['last_night_str']),
      targetHours: _asDouble(json['target_hours']),
      target: _asString(json['target_str']),
      status: _asString(json['status']),
    );
  }
}

class WeeklyConsistency {
  const WeeklyConsistency({
    required this.date,
    required this.dayName,
    required this.percent,
    required this.isCurrent,
    required this.isFuture,
  });

  final String date;
  final String dayName;
  final int percent;
  final bool isCurrent;
  final bool isFuture;

  factory WeeklyConsistency.fromJson(Map<String, dynamic> json) {
    return WeeklyConsistency(
      date: _asString(json['date']),
      dayName: _asString(json['day_name']),
      percent: _asInt(json['percent']),
      isCurrent: _asBool(json['is_current']),
      isFuture: _asBool(json['is_future']),
    );
  }
}

class HabitDashboard {
  const HabitDashboard({
    required this.selectedDate,
    required this.habits,
    required this.summary,
  });

  final String selectedDate;
  final List<HabitEntry> habits;
  final HabitSummary summary;

  factory HabitDashboard.fromJson(Map<String, dynamic> json) {
    final habitsJson = json['habits'];
    final summaryJson = _asMap(json['summary']);

    return HabitDashboard(
      selectedDate: _asString(json['selected_date']),
      habits: habitsJson is List
          ? habitsJson
              .whereType<Map>()
              .map((item) => HabitEntry.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList()
          : const [],
      summary: HabitSummary.fromJson(summaryJson),
    );
  }
}

int _asInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

bool _asBool(Object? value) {
  if (value is bool) return value;
  return value?.toString().toLowerCase() == 'true';
}

String _asString(Object? value) => value?.toString() ?? '';

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}
