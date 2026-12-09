import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/screens/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // One CookieRequest for the whole app, so the Django session cookie set at
    // login is reused by every module. Read it with
    // `context.watch<CookieRequest>()` or `context.read<CookieRequest>()`.
    return Provider(
      create: (_) => CookieRequest(),
      child: MaterialApp(
        title: 'KoSehat Mobile',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const LoginPage(),
      ),
    );
  }
}

