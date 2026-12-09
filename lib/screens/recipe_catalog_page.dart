import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/recipe.dart';
import 'package:kosehat_mobile/screens/education_article_page.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';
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
    _tabController.addListener(() => setState(() {}));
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
      backgroundColor: RecipeColors.background,
      appBar: recipeAppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Cari resep',
                  hintStyle: const TextStyle(color: Colors.white70),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.12),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  _query = value.trim();
                  _tabController.animateTo(0);
                  _reload();
                },
              )
            : const RecipeBrandTitle(title: 'Resep & Edukasi'),
        actions: [
          RecipeCircleButton(
            icon: _searching ? Icons.close : Icons.search,
            tooltip: _searching ? 'Tutup pencarian' : 'Cari resep',
            onPressed: _searching
                ? _closeSearch
                : () => setState(() => _searching = true),
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: RecipeSegmentedTabs(
              labels: const ['Resep', 'Edukasi'],
              selectedIndex: _tabController.index,
              onSelect: _tabController.animateTo,
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                Column(
                  children: [
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          for (final option in recipeFilterOptions)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _FilterPill(
                                label: option.label,
                                selected: option == _filter,
                                onTap: () {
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
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const RecipeMessage(
                              message: 'Memuat resep...',
                            );
                          }
                          if (snapshot.hasError) {
                            return RecipeMessage(
                              message: 'Resep gagal dimuat.',
                              onRetry: () => _reload(page: _page),
                            );
                          }
                          final page = snapshot.data!;
                          if (page.recipes.isEmpty) {
                            return const RecipeMessage(
                              message: 'Belum ada resep yang cocok.',
                            );
                          }
                          return ListView(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Resep untukmu',
                                        style: RecipeText.section,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        border: Border.all(
                                          color: RecipeColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        '${page.totalCount} resep sesuai',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: RecipeColors.olive,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              for (final recipe in page.recipes)
                                RecipeCard(recipe: recipe),
                              _Pagination(
                                page: page,
                                onSelect: (number) => _reload(page: number),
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
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? RecipeColors.yellow : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? RecipeColors.yellowBorder : RecipeColors.border,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: RecipeColors.textDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pagination extends StatelessWidget {
  final RecipePage page;
  final ValueChanged<int> onSelect;

  const _Pagination({required this.page, required this.onSelect});

  Widget _box({
    required Widget child,
    required VoidCallback? onTap,
    bool active = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: active ? RecipeColors.olive : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: active ? RecipeColors.olive : RecipeColors.border,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox(width: 34, height: 34, child: Center(child: child)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        runSpacing: 6,
        children: [
          _box(
            onTap: page.hasPrevious
                ? () => onSelect(page.currentPage - 1)
                : null,
            child: Icon(
              Icons.chevron_left,
              size: 18,
              color: page.hasPrevious
                  ? RecipeColors.textDark
                  : RecipeColors.border,
            ),
          ),
          for (var number = 1; number <= page.totalPages; number++)
            _box(
              active: number == page.currentPage,
              onTap: number == page.currentPage ? null : () => onSelect(number),
              child: Text(
                '$number',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: number == page.currentPage
                      ? Colors.white
                      : RecipeColors.textDark,
                ),
              ),
            ),
          _box(
            onTap: page.hasNext ? () => onSelect(page.currentPage + 1) : null,
            child: Icon(
              Icons.chevron_right,
              size: 18,
              color: page.hasNext ? RecipeColors.textDark : RecipeColors.border,
            ),
          ),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RecipeColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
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
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 170,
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
                    Text(recipe.title, style: RecipeText.cardTitle),
                    const SizedBox(height: 8),
                    RecipeMetaLine(
                      parts: [
                        '${recipe.prepTimeMinutes} menit',
                        recipe.estimatedCostFormatted,
                        '${recipe.proteinGrams} g protein',
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
