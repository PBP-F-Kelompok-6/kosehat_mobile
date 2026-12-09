import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/main.dart';
import 'package:kosehat_mobile/screens/login_page.dart';

void main() {
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final url = ApiConfig.url('/auth/register/');

  testWidgets('Login opens the Django registration flow and can return', (
    tester,
  ) async {
    final launchedUrls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      expect(call.method, 'launch');
      launchedUrls.add(call.arguments['url'] as String);
      return true;
    });

    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Daftar akun'));
    await tester.pumpAndSettle();
    expect(find.text('Buat akun KoSehat'), findsOneWidget);

    await tester.tap(find.text('Buka formulir daftar'));
    await tester.pumpAndSettle();
    expect(launchedUrls, [url]);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('Registration falls back to a selectable URL on launch failure', (
    tester,
  ) async {
    final browserModes = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      expect(call.arguments['url'], url);
      browserModes.add(call.arguments['useWebView'] as bool);
      return false;
    });

    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Daftar akun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka formulir daftar'));
    await tester.pumpAndSettle();

    expect(browserModes, [true, false]);
    expect(find.widgetWithText(SelectableText, url), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));
}
