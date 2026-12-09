import 'package:flutter/material.dart';
import 'package:kosehat_mobile/screens/menu.dart';
import 'package:kosehat_mobile/screens/authentication_page.dart';
import 'package:kosehat_mobile/screens/meal_planner_page.dart';
import 'package:kosehat_mobile/screens/habit_tracker_page.dart';
import 'package:kosehat_mobile/screens/dashboard_analytics_page.dart';
import 'package:kosehat_mobile/screens/login_page.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_page.dart';
import 'package:kosehat_mobile/eco_actions/eco_pages.dart';
import 'package:kosehat_mobile/services/auth_api.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

class LeftDrawer extends StatefulWidget {
  const LeftDrawer({super.key});

  @override
  State<LeftDrawer> createState() => _LeftDrawerState();
}

class _LeftDrawerState extends State<LeftDrawer> {
  bool _loggingOut = false;

  void _open(Widget page) {
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    final auth = AuthApi(context.read<CookieRequest>());
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _loggingOut = true);
    try {
      await auth.logout();
      if (!navigator.mounted) return;
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        (_) => false,
      );
    } on AuthApiException catch (error) {
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on Exception {
      if (messenger.mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Tidak dapat keluar. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.teal),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'KoSehat Mobile',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Sustainable Living Tracker for UI Campus Life',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Halaman Utama'),
            onTap: _loggingOut ? null : () => _open(const MyHomePage()),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profil Pengguna'),
            onTap: _loggingOut ? null : () => _open(const AuthenticationPage()),
          ),
          ListTile(
            leading: const Icon(Icons.restaurant_menu),
            title: const Text('Meal Planner & Eco-Diet'),
            onTap: _loggingOut ? null : () => _open(const MealPlannerPage()),
          ),
          ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: const Text('Health & Habit Tracker'),
            onTap: _loggingOut ? null : () => _open(const HabitTrackerPage()),
          ),
          ListTile(
            leading: const Icon(Icons.analytics_outlined),
            title: const Text('Dashboard & Impact Analytics'),
            onTap: _loggingOut
                ? null
                : () => _open(const DashboardAnalyticsPage()),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('Katalog Resep & Eco-Mindfulness'),
            onTap: _loggingOut ? null : () => _open(const RecipeCatalogPage()),
          ),
          ListTile(
            leading: const Icon(Icons.eco_outlined),
            title: const Text('Eco Actions'),
            onTap: _loggingOut ? null : () => _open(const EcoOverviewPage()),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(_loggingOut ? 'Sedang keluar…' : 'Keluar'),
            onTap: _loggingOut ? null : _logout,
          ),
        ],
      ),
    );
  }
}
