import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/recipe.dart';
import 'package:kosehat_mobile/screens/education_article_page.dart';
import 'package:kosehat_mobile/screens/recipe_detail_page.dart';
import 'package:kosehat_mobile/widgets/left_drawer.dart';

class RecipeFilterOption {
  final String label;
  final String tag;
  final String maxCost;
  final String maxTime;

  const RecipeFilterOption(
    this.label, {
    this.tag = '',
    this.maxCost = '',
    this.maxTime = '',
  });
}

const recipeFilterOptions = [
  RecipeFilterOption('Semua'),
  RecipeFilterOption('≤ Rp15.000', maxCost: '15000'),
  RecipeFilterOption('≤ 20 menit', maxTime: '20'),
  RecipeFilterOption('Tinggi protein', tag: 'Tinggi protein'),
  RecipeFilterOption('Plant-based', tag: 'Plant-based'),
  RecipeFilterOption('Tanpa kulkas', tag: 'Minim alat'),
];

class RecipeCatalogPage extends StatefulWidget {
  const RecipeCatalogPage({super.key});

  @override
  State<RecipeCatalogPage> createState() => _RecipeCatalogPageState();
}

class _RecipeCatalogPageState extends State<RecipeCatalogPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );
  RecipeFilterOption _filter = recipeFilterOptions.first;
  String _query = '';
  int _page = 1;
  bool _searching = false;
  late Future<RecipePage> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _closeSearch() {
    _searchController.clear();
    setState(() => _searching = false);
    if (_query.isNotEmpty) {
      _query = '';
      _reload();
    }
  }

  Future<RecipePage> _fetch() async {
    final request = context.read<CookieRequest>();
    final params = {
      'q': _query,
      'tag': _filter.tag,
      'max_cost': _filter.maxCost,
      'max_time': _filter.maxTime,
      'page': '$_page',
    }..removeWhere((key, value) => value.isEmpty);
    final uri = Uri.parse(ApiConfig.url('/catalog/api/filter/'))
        .replace(queryParameters: params);
    final response = await request.get(uri.toString());
    return RecipePage.fromJson(response as Map<String, dynamic>);
  }

  void _reload({int page = 1}) {
    setState(() {
      _page = page;
      _future = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Cari resep',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  _query = value.trim();
                  _tabController.animateTo(0);
                  _reload();
                },
              )
            : const Text('Resep & Edukasi'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            tooltip: _searching ? 'Tutup pencarian' : 'Cari resep',
            onPressed: _searching
                ? _closeSearch
                : () => setState(() => _searching = true),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Resep'),
            Tab(text: 'Edukasi'),
          ],
        ),
      ),
      drawer: const LeftDrawer(),
      body: TabBarView(
        controller: _tabController,
        children: [
          Column(
            children: [
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final option in recipeFilterOptions)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(option.label),
                          selected: option == _filter,
                          onSelected: (_) {
                            _filter = option;
                            _reload();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<RecipePage>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const _RecipeMessage(message: 'Memuat resep...');
                    }
                    if (snapshot.hasError) {
                      return _RecipeMessage(
                        message: 'Resep gagal dimuat.',
                        onRetry: () => _reload(page: _page),
                      );
                    }
                    final page = snapshot.data!;
                    if (page.recipes.isEmpty) {
                      return const _RecipeMessage(
                        message: 'Belum ada resep yang cocok.',
                      );
                    }
                    return Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: page.recipes.length,
                            itemBuilder: (context, index) =>
                                RecipeCard(recipe: page.recipes[index]),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left),
                                onPressed: page.hasPrevious
                                    ? () => _reload(page: page.currentPage - 1)
                                    : null,
                              ),
                              Text('${page.currentPage} / ${page.totalPages}'),
                              IconButton(
                                icon: const Icon(Icons.chevron_right),
                                onPressed: page.hasNext
                                    ? () => _reload(page: page.currentPage + 1)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          const EducationArticleList(),
        ],
      ),
    );
  }
}

class RecipeCard extends StatelessWidget {
  final Recipe recipe;

  const RecipeCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetailPage(recipeId: recipe.id),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty)
              Image.network(
                recipe.imageUrl!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 160,
                  child: Center(child: Icon(Icons.restaurant, size: 48)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recipe.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _RecipeMessage({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}
