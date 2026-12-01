import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import 'package:kosehat_mobile/main.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_page.dart';

void main() {
  testWidgets('App opens on the KoSehat home page', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('KoSehat Mobile'), findsOneWidget);
    expect(find.text('Selamat Datang di KoSehat Mobile!'), findsOneWidget);
  });

  testWidgets('CookieRequest is available to every page', (tester) async {
    await tester.pumpWidget(const MyApp());

    final context = tester.element(find.byType(Scaffold));
    expect(context.read<CookieRequest>(), isA<CookieRequest>());
  });

  testWidgets('Drawer navigates to a module page', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Katalog Resep & Eco-Mindfulness'));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeCatalogPage), findsOneWidget);
  });
}
