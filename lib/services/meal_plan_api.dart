import 'dart:async';

import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/meal_plan.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

class MealPlanApi {
  const MealPlanApi(this.request);
  final CookieRequest request;

  Future<List<MealPlan>> fetchPlans() async {
    dynamic response;
    try {
      response = await request.get(ApiConfig.url('/meal/api/plans/'));
    } on FormatException {
      throw const MealPlanApiException(
        'Server mengirim halaman HTML, bukan JSON. Endpoint GET /meal/api/plans/ belum tersedia atau URL backend belum tepat.',
      );
    }
    if (response is Map<String, dynamic> &&
        (response['status'] == false || response['success'] == false)) {
      throw MealPlanApiException(_message(response));
    }
    final dynamic rows = response is List
        ? response
        : response is Map<String, dynamic>
        ? response['plans'] ??
              response['meals'] ??
              response['results'] ??
              response['data']
        : null;
    if (rows is! List) {
      throw const MealPlanApiException(
        'Format respons daftar menu tidak cocok. API harus mengembalikan JSON berupa daftar rencana makan.',
      );
    }
    return rows
        .whereType<Map>()
        .map((row) => MealPlan.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> _prepareCsrfToken() async {
    final dynamic response = await request
        .get(ApiConfig.url('/auth/api/csrf/'))
        .timeout(const Duration(seconds: 10));
    final token = response is Map<String, dynamic>
        ? response['csrfToken']?.toString()
        : null;
    if (token == null || token.isEmpty) {
      throw const MealPlanApiException(
        'Token keamanan dari Django tidak tersedia. Restart backend lalu coba lagi.',
      );
    }
    request.headers['X-CSRFToken'] = token;
  }

  Future<Map<String, dynamic>> estimateCalories(String ingredients) async {
    try {
      await _prepareCsrfToken();
      final response = await request
          .post(ApiConfig.url('/meal-planner/hitung-kalori/'), {
            'ingredients': ingredients,
          })
          .timeout(const Duration(seconds: 20));
      if (response is Map<String, dynamic>) {
        if (response['error'] is String) {
          throw MealPlanApiException(response['error'] as String);
        }
        if (response['kcal'] is num && response['items'] is List) {
          return response;
        }
      }
      throw const MealPlanApiException(
        'Respons estimasi kalori dari server tidak valid.',
      );
    } on TimeoutException {
      throw const MealPlanApiException(
        'Server terlalu lama merespons. Pastikan Django berjalan dan coba lagi.',
      );
    } on FormatException {
      throw MealPlanApiException(
        'Server ${ApiConfig.baseUrl} mengirim HTML, bukan JSON. Jika Django berjalan lokal, hentikan Flutter lalu jalankan dengan --dart-define=KOSEHAT_BASE_URL=http://localhost:8000.',
      );
    } finally {
      request.headers.remove('X-CSRFToken');
    }
  }

  Future<void> createPlan(MealPlan plan) async {
    try {
      await _prepareCsrfToken();
      final response = await request.post(
        ApiConfig.url('/meal/api/create-flutter/'),
        plan.toJson().map(
          (key, value) => MapEntry(key, value?.toString() ?? ''),
        ),
      );
      if (response is Map<String, dynamic> &&
          (response['status'] == false || response['success'] == false)) {
        throw MealPlanApiException(_message(response));
      }
      if (response is! Map && response is! List) {
        throw const MealPlanApiException(
          'Server belum mengembalikan JSON. Pastikan endpoint POST /meal/api/create-flutter/ sudah tersedia.',
        );
      }
    } on FormatException {
      throw const MealPlanApiException(
        'Server mengirim halaman HTML, bukan JSON. Endpoint POST /meal/api/create-flutter/ belum tersedia atau URL backend belum tepat.',
      );
    } finally {
      request.headers.remove('X-CSRFToken');
    }
  }

  String _message(Map<String, dynamic> response) {
    final value =
        response['message'] ?? response['detail'] ?? response['error'];
    return value is String && value.isNotEmpty
        ? value
        : 'Permintaan rencana makan gagal.';
  }
}

class MealPlanApiException implements Exception {
  const MealPlanApiException(this.message);
  final String message;
}


