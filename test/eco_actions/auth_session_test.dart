import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/screens/menu.dart';
import 'package:kosehat_mobile/eco_actions/eco_pages.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/eco_actions/api.dart';
import 'package:kosehat_mobile/eco_actions/models.dart';
import 'package:kosehat_mobile/services/auth_api.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

class SessionRequest extends CookieRequest {
  final urls = <String>[];
  String? usedCsrf;
  String? usedReferer;
  @override
  Future init() async {}
  @override
  Future<dynamic> login(String url, dynamic data) async {
    urls.add(url);
    loggedIn = true;
    cookies['sessionid'] = Cookie('sessionid', 'test-session', null);
    cookies['csrftoken'] = Cookie('csrftoken', 'test-csrf', null);
    headers['cookie'] = 'sessionid=test-session;csrftoken=test-csrf';
    return {'status': true};
  }

  @override
  Future<dynamic> get(String url) async {
    urls.add(url);
    expect(headers['cookie'], contains('sessionid=test-session'));
    if (url.endsWith('/auth/api/csrf/')) {
      return {'status': true, 'csrfToken': 'fresh-csrf'};
    }
    if (url.contains('/eco-actions/api/check-ins/')) {
      return {'ok': true, 'check_ins': []};
    }
    final monday = mondayOf(DateTime.now());
    return {
      'ok': true,
      'week_start': isoDate(monday),
      'week_end': isoDate(monday.add(const Duration(days: 6))),
      'total_points': 0,
      'weekly_target': 180,
      'target_reached': false,
      'check_in_count': 0,
      'daily_points': List.generate(
        7,
        (i) => {'date': isoDate(monday.add(Duration(days: i))), 'points': 0},
      ),
    };
  }

  @override
  Future<dynamic> postJson(String url, dynamic data) async {
    urls.add(url);
    usedCsrf = headers['X-CSRFToken'];
    usedReferer = headers['Referer'];
    expect(headers['cookie'], contains('sessionid=test-session'));
    final input = jsonDecode(data as String) as Map<String, dynamic>;
    return {
      'ok': true,
      'check_in': {
        'id': 1,
        ...input,
        'total_points': 0,
        'points_breakdown': {
          'reusable_bottle': 0,
          'save_electricity': 0,
          'reusable_bag': 0,
          'waste_sorting': 0,
        },
      },
    };
  }
}

void main() {
  test(
    'auth and Eco Actions reuse the same request, base URL and CSRF',
    () async {
      final request = SessionRequest();
      await AuthApi(request).login('tester', 'password');
      final repo = CookieEcoRepository(request);
      final today = DateTime.now();
      expect((await repo.summary(today)).points, 0);
      final saved = await repo.save(
        CheckInInput(
          date: today,
          bottle: false,
          electricity: false,
          shopping: false,
          bag: null,
          waste: {},
        ),
      );
      expect(saved.totalPoints, 0);
      expect(request.usedCsrf, 'fresh-csrf');
      expect(request.usedReferer, Uri.parse(ApiConfig.baseUrl).origin);
      expect(request.headers.containsKey('Referer'), isFalse);
      expect(request.urls[0], ApiConfig.url('/auth/api/login/'));
      expect(
        request.urls[1],
        startsWith(ApiConfig.url('/eco-actions/api/weekly-summary/')),
      );
      expect(request.urls[2], ApiConfig.url('/auth/api/csrf/'));
      expect(request.urls[3], ApiConfig.url('/eco-actions/api/check-ins/'));
    },
  );
  test(
    'native PUT, PATCH and DELETE retain the session, fresh CSRF and HTTPS referer',
    () async {
      final request = SessionRequest();
      await AuthApi(request).login('tester', 'password');
      final seen = <String>[];
      final repo = CookieEcoRepository(
        request,
        createClient: () => MockClient((sent) async {
          seen.add(sent.method);
          expect(sent.headers['cookie'], contains('sessionid=test-session'));
          expect(sent.headers['X-CSRFToken'], 'fresh-csrf');
          expect(sent.headers['Referer'], Uri.parse(ApiConfig.baseUrl).origin);
          if (sent.method == 'DELETE') return http.Response('{"ok":true}', 200);
          final input = jsonDecode(sent.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'ok': true,
              'check_in': {
                'id': 1,
                ...input,
                'total_points': 0,
                'points_breakdown': {
                  'reusable_bottle': 0,
                  'save_electricity': 0,
                  'reusable_bag': 0,
                  'waste_sorting': 0,
                },
              },
            }),
            200,
          );
        }),
      );
      await repo.save(
        CheckInInput(
          date: DateTime.now(),
          bottle: false,
          electricity: false,
          shopping: false,
          bag: null,
          waste: {},
        ),
        id: 1,
      );
      await repo.call('PATCH', 'check-ins/1/', {'reusable_bottle': true});
      await repo.delete(1);
      expect(seen, ['PUT', 'PATCH', 'DELETE']);
    },
  );
  testWidgets(
    'shared drawer keeps all modules and opens Eco Actions with shared session',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final request = SessionRequest();
      await AuthApi(request).login('tester', 'password');
      await tester.pumpWidget(
        Provider<CookieRequest>.value(
          value: request,
          child: const MaterialApp(home: MyHomePage()),
        ),
      );
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      for (final name in [
        'Halaman Utama',
        'Profil Pengguna',
        'Meal Planner & Eco-Diet',
        'Health & Habit Tracker',
        'Dashboard & Impact Analytics',
        'Katalog Resep & Eco-Mindfulness',
        'Eco Actions',
        'Keluar',
      ]) {
        expect(
          find.descendant(of: find.byType(Drawer), matching: find.text(name)),
          findsOneWidget,
        );
      }
      await tester.drag(find.byType(Drawer), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('Eco Actions'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EcoOverviewPage), findsOneWidget);
      expect(
        tester.element(find.byType(EcoOverviewPage)).read<CookieRequest>(),
        same(request),
      );
      expect(
        request.urls.any(
          (url) => url.startsWith(ApiConfig.url('/eco-actions/api/')),
        ),
        isTrue,
      );
    },
  );
}
