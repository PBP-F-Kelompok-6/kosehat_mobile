import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/recipe.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Resep'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Recipe>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: Text('Memuat resep...'));
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Resep gagal dimuat.'),
                  TextButton(
                    onPressed: () => setState(() => _future = _fetch()),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }
          final recipe = snapshot.data!;
          final imageUrl = recipe.imageUrl ?? '';
          final textTheme = Theme.of(context).textTheme;
          return ListView(
            children: [
              if (imageUrl.isNotEmpty)
                Image.network(
                  imageUrl.startsWith('/') ? ApiConfig.url(imageUrl) : imageUrl,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 220,
                    child: Center(child: Icon(Icons.restaurant, size: 48)),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.title, style: textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      children: [
                        Text('${recipe.prepTimeMinutes} menit'),
                        Text(recipe.estimatedCostFormatted),
                        Text('${recipe.proteinGrams} g protein'),
                        Text(recipe.tag),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(recipe.description),
                    const SizedBox(height: 20),
                    Text('Bahan', style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (recipe.ingredients.isEmpty)
                      const Text('Belum ada data bahan.'),
                    for (final ingredient in recipe.ingredients)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• ${[_formatAmount(ingredient.amount), ingredient.unit, ingredient.name].where((part) => part.isNotEmpty).join(' ')}',
                        ),
                      ),
                    const SizedBox(height: 20),
                    Text('Peralatan', style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (recipe.equipments.isEmpty)
                      const Text('Belum ada data peralatan.'),
                    for (final equipment in recipe.equipments)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $equipment'),
                      ),
                    const SizedBox(height: 20),
                    Text('Langkah Memasak', style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (recipe.instructions.isEmpty)
                      const Text('Belum ada data langkah memasak.'),
                    for (final instruction in recipe.instructions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '${instruction.number}. ${instruction.step}',
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
