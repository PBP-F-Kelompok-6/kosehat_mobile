import 'package:flutter/material.dart';
import 'package:kosehat_mobile/screens/menu.dart';
import 'package:kosehat_mobile/screens/authentication_page.dart';
import 'package:kosehat_mobile/screens/meal_planner_page.dart';
import 'package:kosehat_mobile/screens/habit_tracker_page.dart';
import 'package:kosehat_mobile/screens/dashboard_analytics_page.dart';
import 'package:kosehat_mobile/screens/login_page.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_page.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';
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

  bool _on<T extends Widget>() =>
      context.findAncestorWidgetOfExactType<T>() != null;

  Widget _item({
    required IconData icon,
    required String title,
    required bool active,
    required VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        dense: true,
        selected: active,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: Colors.transparent,
        selectedTileColor: _DrawerColors.active,
        iconColor: _DrawerColors.text,
        textColor: _DrawerColors.text,
        selectedColor: _DrawerColors.activeText,
        leading: Icon(icon, size: 20),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = _loggingOut;
    return Drawer(
      backgroundColor: RecipeColors.olive,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 20, bottom: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: RecipeColors.yellow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.eco_outlined,
                            color: RecipeColors.olive,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KoSehat Mobile',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'LIVE HEALTHY, LIVE GREEN',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: _DrawerColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Text(
                      'MENU UTAMA',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: _DrawerColors.muted,
                      ),
                    ),
                  ),
                  _item(
                    icon: Icons.home_outlined,
                    title: 'Halaman Utama',
                    active: _on<MyHomePage>(),
                    onTap: busy ? null : () => _open(const MyHomePage()),
                  ),
                  _item(
                    icon: Icons.person_outline,
                    title: 'Profil Pengguna',
                    active: _on<AuthenticationPage>(),
                    onTap: busy
                        ? null
                        : () => _open(const AuthenticationPage()),
                  ),
                  _item(
                    icon: Icons.restaurant_menu,
                    title: 'Meal Planner & Eco-Diet',
                    active: _on<MealPlannerPage>(),
                    onTap: busy ? null : () => _open(const MealPlannerPage()),
                  ),
                  _item(
                    icon: Icons.favorite_border,
                    title: 'Health & Habit Tracker',
                    active: _on<HabitTrackerPage>(),
                    onTap: busy ? null : () => _open(const HabitTrackerPage()),
                  ),
                  _item(
                    icon: Icons.analytics_outlined,
                    title: 'Dashboard & Impact Analytics',
                    active: _on<DashboardAnalyticsPage>(),
                    onTap: busy
                        ? null
                        : () => _open(const DashboardAnalyticsPage()),
                  ),
                  _item(
                    icon: Icons.menu_book_outlined,
                    title: 'Katalog Resep & Eco-Mindfulness',
                    active: _on<RecipeCatalogPage>(),
                    onTap: busy ? null : () => _open(const RecipeCatalogPage()),
                  ),
                  _item(
                    icon: Icons.eco_outlined,
                    title: 'Eco Actions',
                    active: _on<EcoOverviewPage>(),
                    onTap: busy ? null : () => _open(const EcoOverviewPage()),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _DrawerColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: _item(
                icon: Icons.logout,
                title: busy ? 'Sedang keluar…' : 'Keluar',
                active: false,
                onTap: busy ? null : _logout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerColors {
  static const text = Color(0xFFD2DCB6);
  static const muted = Color(0xFF8FA468);
  static const active = Color(0xFFE6EE9C);
  static const activeText = Color(0xFF232E10);
  static const border = Color(0xFF415124);
}
