import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode, debugPrint;
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:kosehat_mobile/config/api_config.dart';

import 'http_client.dart'
    if (dart.library.js_interop) 'http_client_web.dart'
    as platform;
import 'models.dart';
import 'csrf_cookie.dart'
    if (dart.library.js_interop) 'csrf_cookie_web.dart'
    as browser_csrf;

class EcoApiException implements Exception {
  final String message;
  final String? code;
  final int? existingId;
  EcoApiException(this.message, {this.code, this.existingId});
  @override
  String toString() => message;
}

abstract class EcoRepository {
  Future<List<EcoActionCheckIn>> history(DateTime week);
  Future<List<EcoActionCheckIn>> allHistory();
  Future<EcoActionCheckIn> detail(int id);
  Future<WeeklySummary> summary(DateTime week);
  Future<EcoActionCheckIn> save(CheckInInput input, {int? id});
  Future<void> delete(int id);
}

class CookieEcoRepository implements EcoRepository {
  final CookieRequest request;
  CookieEcoRepository(this.request);
  String url(String path) => ApiConfig.url('/eco-actions/api/$path');

  Future<Map<String, dynamic>> call(
    String method,
    String path, [
    Map<String, dynamic>? data,
  ]) async {
    try {
      if (kDebugMode) debugPrint('Eco Actions $method ${url(path)}');
      await request.init();
      dynamic decoded;
      if (method == 'GET') {
        decoded = await request.get(url(path));
      } else {
        final token =
            browser_csrf.browserCsrfToken() ??
            request.cookies['csrftoken']?.value ??
            request.headers['X-CSRFToken'];
        if (token == null || token.isEmpty) {
          throw EcoApiException(
            'Token CSRF tidak tersedia. Silakan masuk kembali atau hubungi pengelola autentikasi.',
          );
        }
        if (method == 'POST') {
          request.headers['X-CSRFToken'] = token;
          decoded = await request.postJson(url(path), jsonEncode(data));
        } else {
          final client = platform.createClient();
          try {
            final headers = Map<String, String>.from(request.headers);
            if (kIsWeb) {
              headers.removeWhere((key, _) => key.toLowerCase() == 'cookie');
            }
            headers['X-CSRFToken'] = token;
            headers['Content-Type'] = 'application/json';
            final uri = Uri.parse(url(path));
            final response = method == 'PUT'
                ? await client.put(
                    uri,
                    headers: headers,
                    body: jsonEncode(data),
                  )
                : await client.delete(uri, headers: headers);
            decoded = jsonDecode(response.body);
            if (response.statusCode >= 400 &&
                decoded is Map &&
                decoded['ok'] != false) {
              throw EcoApiException(
                'Permintaan gagal (${response.statusCode}).',
              );
            }
          } finally {
            client.close();
          }
        }
      }
      if (decoded is! Map) throw EcoApiException('Respons server tidak valid.');
      final result = Map<String, dynamic>.from(decoded);
      if (result['ok'] != true) {
        final message =
            result['message']?.toString() ??
            (result['errors'] as Map?)?.values.join('\n') ??
            'Permintaan gagal.';
        final friendly =
            (message.toLowerCase().contains('authentication credentials') ||
                message.toLowerCase().contains('autentikasi tidak diberikan'))
            ? 'Sesi berakhir. Silakan masuk kembali.'
            : message.toLowerCase().contains('csrf')
            ? 'Validasi CSRF gagal. Silakan masuk kembali.'
            : message;
        throw EcoApiException(
          friendly,
          code: result['code'] as String?,
          existingId: result['existing_check_in_id'] as int?,
        );
      }
      return result;
    } on EcoApiException {
      rethrow;
    } on http.ClientException catch (error) {
      if (kDebugMode) debugPrint('Eco Actions network error: $error');
      throw EcoApiException(
        kIsWeb
            ? 'Browser tidak dapat membaca respons API. Periksa koneksi dan konfigurasi CORS serta credentials server.'
            : 'Tidak dapat terhubung ke server. Periksa koneksi dan coba lagi.',
      );
    } on FormatException catch (error) {
      if (kDebugMode) debugPrint('Eco Actions JSON error: $error');
      throw EcoApiException('Respons server bukan JSON yang valid.');
    } catch (error) {
      if (kDebugMode) debugPrint('Eco Actions unexpected error: $error');
      throw EcoApiException(
        kIsWeb
            ? 'Permintaan gagal. Periksa koneksi, CORS, dan sesi pengguna.'
            : 'Permintaan gagal. Periksa koneksi dan sesi pengguna.',
      );
    }
  }

  @override
  Future<List<EcoActionCheckIn>> history(DateTime week) async =>
      ((await call('GET', 'check-ins/?week=${isoDate(week)}'))['check_ins']
              as List)
          .map(
            (e) =>
                EcoActionCheckIn.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
  @override
  Future<List<EcoActionCheckIn>> allHistory() async =>
      ((await call('GET', 'check-ins/'))['check_ins'] as List)
          .map(
            (e) =>
                EcoActionCheckIn.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
  @override
  Future<EcoActionCheckIn> detail(int id) async => EcoActionCheckIn.fromJson(
    Map<String, dynamic>.from(
      (await call('GET', 'check-ins/$id/'))['check_in'] as Map,
    ),
  );
  @override
  Future<WeeklySummary> summary(DateTime week) async => WeeklySummary.fromJson(
    await call('GET', 'weekly-summary/?week=${isoDate(week)}'),
  );
  @override
  Future<EcoActionCheckIn> save(CheckInInput input, {int? id}) async =>
      EcoActionCheckIn.fromJson(
        Map<String, dynamic>.from(
          (await call(
                id == null ? 'POST' : 'PUT',
                id == null ? 'check-ins/' : 'check-ins/$id/',
                input.toJson(),
              ))['check_in']
              as Map,
        ),
      );
  @override
  Future<void> delete(int id) async {
    await call('DELETE', 'check-ins/$id/');
  }
}
