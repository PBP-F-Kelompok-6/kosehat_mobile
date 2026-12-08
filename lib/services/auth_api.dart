import 'dart:convert';

import 'package:kosehat_mobile/config/api_config.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

class AuthApi {
  const AuthApi(this._request);

  final CookieRequest _request;

  static String get _profileUrl => ApiConfig.url('/auth/api/profile/');

  Future<void> login(String username, String password) async {
    final dynamic response;
    try {
      response = await _request.login(ApiConfig.url('/auth/api/login/'), {
        'username': username,
        'password': password,
      });
    } on FormatException {
      await _clearSession();
      rethrow;
    }
    if (!_request.loggedIn || !_isSuccess(response)) {
      await _clearSession();
      throw AuthApiException(_message(response, 'Login gagal.'));
    }
  }

  Future<void> logout() async {
    _setCsrfHeader();
    final response = await _request.post(
      ApiConfig.url('/auth/api/logout/'),
      null,
    );
    _checkSuccess(response, 'Gagal keluar dari akun.');
    await _clearSession();
  }

  Future<Map<String, dynamic>> loadProfile() async {
    final response = await _request.get(_profileUrl);
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Respons profil harus berupa objek JSON.');
    }
    if (response['status'] == false || response['success'] == false) {
      throw AuthApiException(_message(response, 'Gagal memuat profil.'));
    }
    final preferences = response['profile'];
    final profile = preferences is Map<String, dynamic>
        ? {...response, ...preferences}
        : response;
    if (!profile.containsKey('health_goal') ||
        !profile.containsKey('activity_level') ||
        !profile.containsKey('daily_calorie_target') ||
        !profile.containsKey('daily_water_intake_target')) {
      throw AuthApiException(_message(response, 'Data profil belum lengkap.'));
    }
    return profile;
  }

  Future<void> savePreferences(Map<String, Object> preferences) async {
    _setCsrfHeader();
    try {
      final response = await _request.postJson(
        _profileUrl,
        jsonEncode(preferences),
      );
      _checkSuccess(response, 'Gagal menyimpan preferensi.');
    } finally {
      // postJson can leave this header set when the connection fails.
      _request.headers.remove('Content-Type');
    }
  }

  void _setCsrfHeader() {
    final token = _request.cookies['csrftoken']?.value;
    if (token != null && token.isNotEmpty) {
      _request.headers['X-CSRFToken'] = token;
    } else {
      _request.headers.remove('X-CSRFToken');
    }
  }

  Future<void> _clearSession() async {
    _request.loggedIn = false;
    _request.jsonData = {};
    _request.cookies = {};
    _request.headers.remove('cookie');
    _request.headers.remove('X-CSRFToken');
    await _request.persist('{}');
  }

  static bool _isSuccess(dynamic response) {
    return response is Map<String, dynamic> &&
        (response['status'] ?? response['success']) == true;
  }

  static void _checkSuccess(dynamic response, String fallback) {
    if (!_isSuccess(response)) {
      throw AuthApiException(_message(response, fallback));
    }
  }

  static String _message(dynamic response, String fallback) {
    if (response is Map<String, dynamic>) {
      final message = response['message'] ?? response['detail'];
      if (message is String && message.isNotEmpty) return message;
    }
    return fallback;
  }
}

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;
}
