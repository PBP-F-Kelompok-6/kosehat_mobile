import 'package:flutter/material.dart';
import 'package:kosehat_mobile/eco_actions/eco_pages.dart';
import 'package:kosehat_mobile/screens/authentication_page.dart';
import 'package:kosehat_mobile/screens/habit_tracker_page.dart';
import 'package:kosehat_mobile/screens/meal_planner_page.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_page.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';
import 'package:kosehat_mobile/widgets/left_drawer.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RecipeColors.background,
      appBar: recipeAppBar(
        title: const RecipeBrandTitle(
          title: 'KoSehat Mobile',
          subtitle: 'KOSEHAT • LIVE HEALTHY, LIVE GREEN',
        ),
      ),
      drawer: const LeftDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _WelcomeBanner(),
          const SizedBox(height: 24),
          const Text(
            'Explore KoSehat',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4A3426),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pilih fitur yang ingin kamu gunakan.',
            style: RecipeText.muted,
          ),
          const SizedBox(height: 16),
          const IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ModuleCard(
                    icon: Icons.person_outline,
                    iconColor: Color(0xFF2F7D6D),
                    tileColor: Color(0xFFE2EFEC),
                    title: 'Profil Pengguna',
                    subtitle: 'Kelola profil dan target kesehatan',
                    page: AuthenticationPage(),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _ModuleCard(
                    icon: Icons.restaurant_outlined,
                    iconColor: Color(0xFFB4652A),
                    tileColor: Color(0xFFFBE8D7),
                    title: 'Meal Planner & Eco-Diet',
                    subtitle: 'Rencanakan makanan sehatmu',
                    page: MealPlannerPage(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ModuleCard(
                    icon: Icons.favorite_border,
                    iconColor: Color(0xFFB54A4A),
                    tileColor: Color(0xFFF7E1E1),
                    title: 'Health & Habit Tracker',
                    subtitle: 'Bangun kebiasaan sehat setiap hari',
                    page: HabitTrackerPage(),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _ModuleCard(
                    icon: Icons.menu_book_outlined,
                    iconColor: Color(0xFF6B5BA8),
                    tileColor: Color(0xFFECE7F7),
                    title: 'Katalog Resep & Eco-Mindfulness',
                    subtitle: 'Temukan resep dan inspirasi hidup sehat',
                    page: RecipeCatalogPage(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _ModuleCard(
            icon: Icons.eco_outlined,
            iconColor: Color(0xFF5D7A2E),
            tileColor: Color(0xFFE6EDD3),
            title: 'Eco Actions',
            subtitle: 'Catat aktivitas ramah lingkungan',
            page: EcoOverviewPage(),
          ),
          const SizedBox(height: 28),
          const Icon(Icons.eco_outlined, size: 20, color: RecipeColors.accent),
          const SizedBox(height: 6),
          const Text(
            'Small steps, healthier lives, greener campus.',
            textAlign: TextAlign.center,
            style: RecipeText.muted,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: RecipeColors.olive,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.spa_outlined, size: 14, color: Color(0xFFB7D27A)),
              SizedBox(width: 6),
              Text(
                'LIVE HEALTHY, LIVE GREEN',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Color(0xFFD2DCB6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Selamat datang di KoSehat!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Mulai langkah kecil untuk hidup lebih sehat dan ramah lingkungan.',
            style: TextStyle(fontSize: 13, height: 1.4, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Transform.rotate(
                  angle: -0.5,
                  child: const Icon(
                    Icons.eco,
                    size: 34,
                    color: Color(0xFF8DB04A),
                  ),
                ),
                const Icon(Icons.spa, size: 44, color: Color(0xFFB7D27A)),
                Transform.rotate(
                  angle: 0.4,
                  child: const Icon(
                    Icons.eco,
                    size: 30,
                    color: Color(0xFF8DB04A),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 30),
                  child: Icon(
                    Icons.circle,
                    size: 8,
                    color: RecipeColors.yellow,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color tileColor;
  final String title;
  final String subtitle;
  final Widget page;

  const _ModuleCard({
    required this.icon,
    required this.iconColor,
    required this.tileColor,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => page)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 150),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RecipeColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: tileColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.north_east,
                    size: 16,
                    color: RecipeColors.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: RecipeColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: RecipeText.muted),
            ],
          ),
        ),
      ),
    );
  }
}
