import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/main.dart';
import 'package:kosehat_mobile/screens/login_page.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_page.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('App opens on the KoSehat login page with a shared request', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('KoSehat Mobile'), findsOneWidget);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byTooltip('Open navigation menu'), findsNothing);
    expect(
      tester.element(find.byType(LoginPage)).read<CookieRequest>(),
      isA<CookieRequest>(),
    );
  });

  testWidgets('Successful login opens Home and enables module navigation', (
    tester,
  ) async {
    final request = _FakeCookieRequest();
    await _login(tester, request);
    expect(find.text('Selamat datang di KoSehat!'), findsOneWidget);
    expect(request.loginData, {
      'username': 'zidane',
      'password': 'contoh sandi',
    });

    await _openDrawerItem(tester, 'Katalog Resep & Eco-Mindfulness');
    expect(find.byType(RecipeCatalogPage), findsOneWidget);
  });

  testWidgets('Failed login keeps the user on the login page', (tester) async {
    final request = _FakeCookieRequest()..loginSucceeds = false;
    await _login(tester, request);

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Kredensial salah.'), findsOneWidget);
    expect(request.loggedIn, isFalse);
  });

  testWidgets('Profile loads and validates then saves edited preferences', (
    tester,
  ) async {
    final request = _FakeCookieRequest();
    await _login(tester, request);
    await _openDrawerItem(tester, 'Profil Pengguna');

    expect(find.text('zidane@example.test'), findsOneWidget);
    final calories = find.widgetWithText(
      TextFormField,
      'Target kalori harian (kcal)',
    );
    final water = find.widgetWithText(
      TextFormField,
      'Target air harian (liter)',
    );
    final save = find.widgetWithText(FilledButton, 'Simpan preferensi');
    final profileScroll = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    expect(tester.widget<TextFormField>(calories).controller!.text, '2000');

    await tester.enterText(calories, '0');
      await tester.pumpAndSettle();
    await tester.scrollUntilVisible(save, 160, scrollable: profileScroll);
      await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(request.savedPreferences, isNull);
      expect(find.text('Masukkan bilangan bulat positif.'), findsOneWidget);

    await tester.ensureVisible(calories);
    await tester.enterText(calories, '2100');
    await tester.ensureVisible(water);
    await tester.enterText(water, '2,5');
      await tester.pumpAndSettle();
    await tester.scrollUntilVisible(save, 160, scrollable: profileScroll);
      await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(request.savedPreferences, {
      'health_goal': 'EAT_HEALTHIER',
      'activity_level': 'MODERATE',
      'daily_calorie_target': 2100,
      'daily_water_intake_target': 2.5,
      'dietary_restrictions': 'Vegetarian',
    });
    expect(find.text('Preferensi kesehatan tersimpan.'), findsOneWidget);
  });

  testWidgets('Drawer logout clears the session and returns to login', (
    tester,
  ) async {
    final request = _FakeCookieRequest();
    await _login(tester, request);
    await _openDrawerItem(tester, 'Keluar');

    expect(request.logoutCalled, isTrue);
    expect(request.loggedIn, isFalse);
    expect(request.persistedCookies, '{}');
    expect(request.headers.containsKey('cookie'), isFalse);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(
      Navigator.of(tester.element(find.byType(LoginPage))).canPop(),
      isFalse,
    );
  });
}

Future<void> _login(WidgetTester tester, _FakeCookieRequest request) async {
  await tester.pumpWidget(
    Provider<CookieRequest>.value(
      value: request,
      child: const MaterialApp(home: LoginPage()),
    ),
  );
  await tester.enterText(find.byType(TextFormField).at(0), ' zidane ');
  await tester.enterText(find.byType(TextFormField).at(1), 'contoh sandi');
  await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
  await tester.pumpAndSettle();
}

Future<void> _openDrawerItem(WidgetTester tester, String title) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
  final item = find.descendant(
    of: find.byType(Drawer),
    matching: find.text(title),
  );
  await tester.scrollUntilVisible(
    item,
    160,
    scrollable: find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pumpAndSettle();
}

class _FakeCookieRequest extends CookieRequest {
  bool loginSucceeds = true;
  bool logoutCalled = false;
  dynamic loginData;
  Map<String, dynamic>? savedPreferences;
  String? persistedCookies;

  @override
  Future<dynamic> login(String url, dynamic data) async {
    expect(url, ApiConfig.url('/auth/api/login/'));
    loginData = data;
    loggedIn = loginSucceeds;
    if (loginSucceeds) headers['cookie'] = 'sessionid=test';
    return {'status': loginSucceeds, 'message': 'Kredensial salah.'};
  }

  @override
  Future<dynamic> get(String url) async {
    expect(url, ApiConfig.url('/auth/api/profile/'));
    expect(loggedIn, isTrue);
    return {
      'username': 'zidane',
      'email': 'zidane@example.test',
      'profile': {
        'health_goal': 'EAT_HEALTHIER',
        'activity_level': 'MODERATE',
        'daily_calorie_target': 2000,
        'daily_water_intake_target': 2.0,
        'dietary_restrictions': 'Vegetarian',
      },
    };
  }

  @override
  Future<dynamic> postJson(String url, dynamic data) async {
    expect(url, ApiConfig.url('/auth/api/profile/'));
    expect(loggedIn, isTrue);
    savedPreferences = jsonDecode(data as String) as Map<String, dynamic>;
    return {'status': true};
  }

  @override
  Future<dynamic> post(String url, dynamic data) async {
    expect(url, ApiConfig.url('/auth/api/logout/'));
    expect(loggedIn, isTrue);
    logoutCalled = true;
    return {'status': true};
  }

  @override
  Future<dynamic> persist(String cookies) async {
    persistedCookies = cookies;
  }
}
