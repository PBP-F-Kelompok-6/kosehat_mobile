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
    final log = _asMap(json['log']);
    return HabitEntry(
      id: _asInt(json['id']),
      title: _asString(json['title']),
      category: _asString(json['category']),
      targetValue: _asInt(json['target_value']),
      unit: _asString(json['unit']),
      currentValue: _asInt(log['current_value'] ?? json['current_value']),
      progressPercent: _asInt(
        log['progress_percent'] ?? json['progress_percent'],
      ),
      isCompleted: _asBool(log['is_completed'] ?? json['is_completed']),
      loggedTime: _asString(log['logged_time'] ?? json['logged_time']),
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
    final focusJson = _asMap(json['focus']);
    final hasFocusMap = focusJson.isNotEmpty;
    final consistencyJson = json['weekly_consistency'];

    final targetFocusMinutes = _asInt(
      hasFocusMap ? focusJson['focus_minutes'] : json['target_focus_minutes'],
    );
    final loggedFocusMinutes = _asInt(
      hasFocusMap
          ? focusJson['logged_focus_minutes']
          : json['logged_focus_minutes'],
    );
    final focusTimeStr = _asString(json['focus_time_str']);
    final targetFocusStr = _asString(json['target_focus_str']);

    return HabitSummary(
      total: _asInt(json['total']),
      completed: _asInt(json['completed']),
      progressPercent: _asInt(json['progress_percent']),
      streak: _asInt(json['streak']),
      bestStreak: _asInt(json['best_streak']),
      targetFocusMinutes: targetFocusMinutes,
      loggedFocusMinutes: loggedFocusMinutes,
      focusTime: hasFocusMap || focusTimeStr.isEmpty
          ? _formatMinutes(loggedFocusMinutes)
          : focusTimeStr,
      focusTarget: hasFocusMap || targetFocusStr.isEmpty
          ? _formatMinutes(targetFocusMinutes)
          : targetFocusStr,
      isTargetReached: _asBool(
        hasFocusMap
            ? focusJson['focus_target_reached']
            : json['is_target_reached'],
      ),
      hydration: HydrationSummary.fromJson(hydrationJson),
      sleep: SleepSummary.fromJson(sleepJson),
      weeklyConsistency: consistencyJson is List
          ? consistencyJson
                .whereType<Map>()
                .map(
                  (item) => WeeklyConsistency.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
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
    required this.durationMinutes,
    required this.lastNight,
    required this.targetHours,
    required this.target,
    required this.status,
    required this.bars,
  });

  final int durationMinutes;
  final String lastNight;
  final double targetHours;
  final String target;
  final String status;
  final List<SleepBar> bars;

  factory SleepSummary.fromJson(Map<String, dynamic> json) {
    final durationMinutes = _asInt(json['duration_minutes']);
    final targetHours = _asDouble(json['target_hours']);
    final lastNightStr = _asString(json['last_night_str']);
    final targetStr = _asString(json['target_str']);
    return SleepSummary(
      durationMinutes: durationMinutes,
      lastNight: lastNightStr.isNotEmpty
          ? lastNightStr
          : _formatDuration(durationMinutes),
      targetHours: targetHours,
      target: targetStr.isNotEmpty
          ? targetStr
          : '${_formatHours(targetHours)} jam',
      status: _asString(json['sleep_status'] ?? json['status']),
      bars: json['bars'] is List
          ? (json['bars'] as List)
                .whereType<Map>()
                .map(
                  (item) => SleepBar.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }
}

class SleepBar {
  const SleepBar({
    required this.date,
    required this.dayInitial,
    required this.durationMinutes,
    required this.duration,
    required this.heightPercent,
    required this.isLatest,
  });

  final String date;
  final String dayInitial;
  final int durationMinutes;
  final String duration;
  final int heightPercent;
  final bool isLatest;

  factory SleepBar.fromJson(Map<String, dynamic> json) {
    return SleepBar(
      date: _asString(json['date']),
      dayInitial: _asString(json['day_initial']),
      durationMinutes: _asInt(json['duration_minutes']),
      duration: _asString(json['duration_str']),
      heightPercent: _asInt(json['height_percent']),
      isLatest: _asBool(json['is_latest']),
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
      selectedDate: _asString(json['selected_date'] ?? json['date']),
      habits: habitsJson is List
          ? habitsJson
                .whereType<Map>()
                .map(
                  (item) =>
                      HabitEntry.fromJson(Map<String, dynamic>.from(item)),
                )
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

String _formatMinutes(int minutes) {
  final safeMinutes = minutes < 0 ? 0 : minutes;
  final hours = safeMinutes ~/ 60;
  final mins = safeMinutes % 60;
  if (hours > 0 && mins > 0) return '${hours}j ${mins}m';
  if (hours > 0) return '${hours}j';
  return '${mins}m';
}

String _formatDuration(int minutes) => _formatMinutes(minutes);

String _formatHours(double hours) {
  return hours == hours.roundToDouble()
      ? hours.toInt().toString()
      : hours.toString();
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}
