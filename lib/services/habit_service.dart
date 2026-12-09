import 'package:pbp_django_auth/pbp_django_auth.dart';

import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/habit.dart';

class HabitApiException implements Exception {
  const HabitApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class HabitService {
  HabitService(this.request);

  final CookieRequest request;

  // These paths mirror the existing PTS habit_tracker URLs. Keep them here so
  // a future DRF contract change only affects this module's adapter.
  static const _habitsPath = '/habit-tracker/api/habits/';
  static const _addHabitPath = '/habit-tracker/api/add/';
  static const _togglePath = '/habit-tracker/api/toggle/';
  static const _progressPath = '/habit-tracker/api/progress/';
  static const _deletePath = '/habit-tracker/api/delete/';
  static const _energyPath = '/habit-tracker/api/energy/';
  static const _focusPath = '/habit-tracker/api/focus/add/';
  static const _sleepPath = '/habit-tracker/api/sleep/settings/';
  static const _hydrationPath = '/habit-tracker/api/hydration/add/';

  Future<HabitDashboard> fetchHabits({DateTime? date}) async {
    try {
      final response = await request.get(ApiConfig.url(_withDate(_habitsPath, date)));
      return HabitDashboard.fromJson(_responseMap(response));
    } on FormatException {
      throw const HabitApiException(
        'API habit mengembalikan response bukan JSON. Periksa endpoint '
        'dan session login backend.',
      );
    }
  }

  Future<void> addHabit({
    required String title,
    required String category,
    required int targetValue,
    required String unit,
  }) async {
    await _post(_addHabitPath, <String, String>{
      'title': title,
      'category': category,
      'target_value': '$targetValue',
      'unit': unit,
    });
  }

  Future<void> toggleHabit(int habitId, {DateTime? date}) async {
    await _post(_withDate('$_togglePath$habitId/', date), const {});
  }

  Future<void> addHabitProgress(
    int habitId,
    int additionalValue, {
    DateTime? date,
  }) async {
    await _post(_withDate('$_progressPath$habitId/', date), <String, String>{
      'additional_value': '$additionalValue',
    });
  }

  Future<void> deleteHabit(int habitId) async {
    await _post('$_deletePath$habitId/', const {});
  }

  Future<void> saveEnergy({required int focusMinutes, DateTime? date}) async {
    await _post(_withDate(_energyPath, date), <String, String>{
      'focus_minutes': '$focusMinutes',
    });
  }

  Future<void> addFocusTime(int additionalMinutes, {DateTime? date}) async {
    await _post(_withDate(_focusPath, date), <String, String>{
      'additional_minutes': '$additionalMinutes',
    });
  }

  Future<void> saveSleep({
    required double targetHours,
    required int sleepHours,
    required int sleepMinutes,
    DateTime? date,
  }) async {
    await _post(_withDate(_sleepPath, date), <String, String>{
      'target_hours': '$targetHours',
      'sleep_hours': '$sleepHours',
      'sleep_minutes': '$sleepMinutes',
    });
  }

  Future<void> addHydration(int amountMl, {DateTime? date}) async {
    await _post(_withDate(_hydrationPath, date), <String, String>{
      'amount_ml': '$amountMl',
    });
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> data,
  ) async {
    try {
      final response = await request.post(ApiConfig.url(path), data);
      return _responseMap(response);
    } on FormatException {
      throw const HabitApiException(
        'API habit mengembalikan response bukan JSON. Periksa endpoint '
        'dan session login backend.',
      );
    }
  }

  Map<String, dynamic> _responseMap(dynamic response) {
    if (response is Map) {
      final map = Map<String, dynamic>.from(response);
      if (map['status'] == false) {
        throw HabitApiException(
          map['message']?.toString() ?? 'Permintaan habit gagal.',
        );
      }
      return map;
    }

    throw const HabitApiException('Format response habit tidak valid.');
  }

  String _withDate(String path, DateTime? date) {
    final dateValue = date ?? DateTime.now();
    final dateString =
        '${dateValue.year.toString().padLeft(4, '0')}-'
        '${dateValue.month.toString().padLeft(2, '0')}-'
        '${dateValue.day.toString().padLeft(2, '0')}';
    return '$path?date=$dateString';
  }
}
