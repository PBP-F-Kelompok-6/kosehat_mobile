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

  static const _csrfPath = '/habit-tracker/api/v1/csrf/';
  static const _habitsPath = '/habit-tracker/api/v1/summary/';
  static const _addHabitPath = '/habit-tracker/api/v1/habits/';
  static const _togglePath = '/habit-tracker/api/v1/habits/';
  static const _progressPath = '/habit-tracker/api/v1/habits/';
  static const _deletePath = '/habit-tracker/api/v1/habits/';
  static const _focusPath = '/habit-tracker/api/v1/focus/';
  static const _sleepPath = '/habit-tracker/api/v1/sleep/';
  static const _hydrationPath = '/habit-tracker/api/v1/hydration/';

  Future<HabitDashboard> fetchHabits({DateTime? date}) async {
    try {
      final response = await request.get(ApiConfig.url(_withDate(_habitsPath, date)));
      return HabitDashboard.fromJson(
        _responseMap(response, requireDashboardKeys: true),
      );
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
    await _post(_withDate('$_togglePath$habitId/toggle/', date), const {});
  }

  Future<void> addHabitProgress(
    int habitId,
    int additionalValue, {
    DateTime? date,
  }) async {
    await _post(
      _withDate('$_progressPath$habitId/progress/', date),
      <String, String>{'additional_value': '$additionalValue'},
    );
  }

  Future<void> deleteHabit(int habitId) async {
    await _post('$_deletePath$habitId/archive/', const {});
  }

  Future<void> addFocusTime(int additionalMinutes, {DateTime? date}) async {
    await _post(_withDate(_focusPath, date), <String, String>{
      'additional_minutes': '$additionalMinutes',
    });
  }

  Future<void> setFocusTarget(int focusMinutes, {DateTime? date}) async {
    await _post(_withDate(_focusPath, date), <String, String>{
      'focus_minutes': '$focusMinutes',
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
      'duration_minutes': '${sleepHours * 60 + sleepMinutes}',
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
      final csrfResponse = await request.get(ApiConfig.url(_csrfPath));
      final cookieToken = request.cookies['csrftoken']?.value;
      final bodyToken = csrfResponse is Map
          ? csrfResponse['csrf_token']?.toString()
          : null;
      final csrfToken = (cookieToken != null && cookieToken.isNotEmpty)
          ? cookieToken
          : bodyToken;
      if (csrfToken != null && csrfToken.isNotEmpty) {
        request.headers['X-CSRFToken'] = csrfToken;
      }
      final response = await request.post(ApiConfig.url(path), data);
      return _responseMap(response);
    } on FormatException {
      throw const HabitApiException(
        'API habit mengembalikan response bukan JSON. Periksa endpoint '
        'dan session login backend.',
      );
    }
  }

  Map<String, dynamic> _responseMap(
    dynamic response, {
    bool requireDashboardKeys = false,
  }) {
    if (response is Map) {
      final map = Map<String, dynamic>.from(response);
      if (map['status'] == false) {
        throw HabitApiException(
          map['message']?.toString() ?? 'Permintaan habit gagal.',
        );
      }
      final detail = map['detail'];
      if (detail != null && detail.toString().isNotEmpty) {
        throw HabitApiException(detail.toString());
      }
      final errors = map['errors'];
      if (errors is Map && errors.isNotEmpty) {
        throw HabitApiException(_extractErrorMessage(errors));
      }
      if (_isFieldErrorMap(map)) {
        throw HabitApiException(_extractErrorMessage(map));
      }
      if (requireDashboardKeys &&
          (!map.containsKey('habits') || !map.containsKey('summary'))) {
        throw const HabitApiException('Format response dashboard tidak valid.');
      }
      return map;
    }

    throw const HabitApiException('Format response habit tidak valid.');
  }

  bool _isFieldErrorMap(Map<String, dynamic> map) {
    if (map.isEmpty) return false;
    var hasStringList = false;
    for (final value in map.values) {
      if (value is List &&
          value.isNotEmpty &&
          value.every((item) => item is String)) {
        hasStringList = true;
      } else if (value is! List) {
        return false;
      }
    }
    return hasStringList;
  }

  String _extractErrorMessage(Map<dynamic, dynamic> errors) {
    for (final entry in errors.entries) {
      final value = entry.value;
      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }
      if (value is Map && value.isNotEmpty) {
        return _extractErrorMessage(value);
      }
      if (value != null && value.toString().isNotEmpty) {
        return value.toString();
      }
    }
    return 'Permintaan habit gagal.';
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
