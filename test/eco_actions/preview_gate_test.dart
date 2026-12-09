import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosehat_mobile/screens/menu.dart';
import 'package:provider/provider.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:kosehat_mobile/eco_actions/preview_repository.dart';
import 'package:kosehat_mobile/eco_actions/models.dart';

void main() {
  testWidgets(
    'explicit preview flag opens overview and check-in without network',
    (tester) async {
      await tester.pumpWidget(
        Provider<CookieRequest>(
          create: (_) => CookieRequest(),
          child: const MaterialApp(home: MyHomePage()),
        ),
      );
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Drawer), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eco Actions'));
      await tester.pumpAndSettle();
      expect(find.text('Eco Actions · PREVIEW'), findsOneWidget);
      expect(find.text('Small actions, big impact.'), findsOneWidget);
      await tester.tap(find.text('+ Catat Aktivitas'));
      await tester.pumpAndSettle();
      expect(find.text('Daily Green Check-in 🌱'), findsOneWidget);
    },
    skip: !const bool.fromEnvironment('ECO_PREVIEW'),
  );
  testWidgets('preview state persists after Home and drawer navigation', (
    tester,
  ) async {
    final date = DateUtilsOnly.date(DateTime.now());
    final entry = await sharedPreviewEcoRepository.save(
      CheckInInput(
        date: date,
        bottle: false,
        electricity: false,
        shopping: false,
        bag: null,
        waste: {},
      ),
    );
    await tester.pumpWidget(
      Provider<CookieRequest>(
        create: (_) => CookieRequest(),
        child: const MaterialApp(home: MyHomePage()),
      ),
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Drawer), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eco Actions'));
    await tester.pumpAndSettle();
    expect(
      (await sharedPreviewEcoRepository.history(date))
          .any((item) => item.id == entry.id),
      isTrue,
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Halaman Utama'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Drawer), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eco Actions'));
    await tester.pumpAndSettle();
    expect(
      (await sharedPreviewEcoRepository.history(date))
          .any((item) => item.id == entry.id),
      isTrue,
    );
    await sharedPreviewEcoRepository.delete(entry.id);
  }, skip: !const bool.fromEnvironment('ECO_PREVIEW'));
}
