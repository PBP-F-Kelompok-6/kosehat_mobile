import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/recipe.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';

class RecipeDetailPage extends StatefulWidget {
  final int recipeId;

  const RecipeDetailPage({super.key, required this.recipeId});

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  late Future<Recipe> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<Recipe> _fetch() async {
    final request = context.read<CookieRequest>();
    final response = await request.get(
      ApiConfig.url('/catalog/api/detail/${widget.recipeId}/'),
    );
    return Recipe.fromJson(
      (response as Map<String, dynamic>)['recipe'] as Map<String, dynamic>,
    );
  }

  String _formatAmount(double? amount) {
    if (amount == null) return '';
    return amount == amount.roundToDouble()
        ? amount.toInt().toString()
        : amount.toStringAsFixed(1);
  }

  Widget _section(String title, List<Widget> children) {
    return RecipePanel(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: RecipeText.section),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7, right: 10),
            child: CircleAvatar(
              radius: 3,
              backgroundColor: RecipeColors.accent,
            ),
          ),
          Expanded(child: Text(text, style: RecipeText.body)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RecipeColors.background,
      appBar: recipeAppBar(
        title: const RecipeBrandTitle(title: 'Detail Resep'),
      ),
      body: FutureBuilder<Recipe>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const RecipeMessage(message: 'Memuat resep...');
          }
          if (snapshot.hasError) {
            return RecipeMessage(
              message: 'Resep gagal dimuat.',
              onRetry: () => setState(() => _future = _fetch()),
            );
          }
          final recipe = snapshot.data!;
          final imageUrl = recipe.imageUrl ?? '';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RecipePanel(
                margin: const EdgeInsets.only(bottom: 16),
                padding: EdgeInsets.zero,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (imageUrl.isNotEmpty)
                        Image.network(
                          imageUrl.startsWith('/')
                              ? ApiConfig.url(imageUrl)
                              : imageUrl,
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox(
                                height: 220,
                                child: Center(
                                  child: Icon(
                                    Icons.restaurant,
                                    size: 48,
                                    color: RecipeColors.textMuted,
                                  ),
                                ),
                              ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RecipeTagPill(label: recipe.tag),
                            const SizedBox(height: 10),
                            Text(recipe.title, style: RecipeText.heading),
                            const SizedBox(height: 8),
                            RecipeMetaLine(
                              parts: [
                                '${recipe.prepTimeMinutes} menit',
                                recipe.estimatedCostFormatted,
                                '${recipe.proteinGrams} g protein',
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(recipe.description, style: RecipeText.body),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _section('Bahan', [
                if (recipe.ingredients.isEmpty)
                  const Text('Belum ada data bahan.', style: RecipeText.muted),
                for (final ingredient in recipe.ingredients)
                  _bullet(
                    [
                      _formatAmount(ingredient.amount),
                      ingredient.unit,
                      ingredient.name,
                    ].where((part) => part.isNotEmpty).join(' '),
                  ),
              ]),
              _section('Peralatan', [
                if (recipe.equipments.isEmpty)
                  const Text(
                    'Belum ada data peralatan.',
                    style: RecipeText.muted,
                  ),
                for (final equipment in recipe.equipments) _bullet(equipment),
              ]),
              _section('Langkah Memasak', [
                if (recipe.instructions.isEmpty)
                  const Text(
                    'Belum ada data langkah memasak.',
                    style: RecipeText.muted,
                  ),
                for (final instruction in recipe.instructions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: RecipeColors.olive,
                          child: Text(
                            '${instruction.number}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(instruction.step, style: RecipeText.body),
                        ),
                      ],
                    ),
                  ),
              ]),
            ],
          );
        },
      ),
    );
  }
}
