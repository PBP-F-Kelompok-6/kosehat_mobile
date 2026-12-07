import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/education_article.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';

class EducationArticleList extends StatefulWidget {
  const EducationArticleList({super.key});

  @override
  State<EducationArticleList> createState() => _EducationArticleListState();
}

class _EducationArticleListState extends State<EducationArticleList> {
  late Future<List<EducationArticle>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<List<EducationArticle>> _fetch() async {
    final request = context.read<CookieRequest>();
    final response = await request.get(ApiConfig.url('/catalog/api/articles/'));
    return ((response as Map<String, dynamic>)['articles'] as List<dynamic>)
        .map((e) => EducationArticle.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EducationArticle>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const RecipeMessage(message: 'Memuat artikel...');
        }
        if (snapshot.hasError) {
          return RecipeMessage(
            message: 'Artikel gagal dimuat.',
            onRetry: () => setState(() => _future = _fetch()),
          );
        }
        final articles = snapshot.data!;
        if (articles.isEmpty) {
          return const RecipeMessage(message: 'Belum ada artikel.');
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            RecipePanel(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Belajar 5 menit',
                          style: RecipeText.heading,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: RecipeColors.tagBackground,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.menu_book_outlined,
                          size: 20,
                          color: RecipeColors.tagText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var index = 0; index < articles.length; index++) ...[
                    if (index > 0) const Divider(color: RecipeColors.border),
                    InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EducationArticleDetailPage(
                            articleId: articles[index].id,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              articles[index].title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: RecipeColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              articles[index].snippet,
                              style: RecipeText.muted,
                            ),
                            const SizedBox(height: 6),
                            RecipeMetaLine(
                              color: RecipeColors.accent,
                              parts: [
                                '${articles[index].readTimeMinutes} menit',
                                articles[index].category,
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class EducationArticleDetailPage extends StatefulWidget {
  final int articleId;

  const EducationArticleDetailPage({super.key, required this.articleId});

  @override
  State<EducationArticleDetailPage> createState() =>
      _EducationArticleDetailPageState();
}

class _EducationArticleDetailPageState
    extends State<EducationArticleDetailPage> {
  late Future<EducationArticle> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<EducationArticle> _fetch() async {
    final request = context.read<CookieRequest>();
    final response = await request.get(
      ApiConfig.url('/catalog/api/article/${widget.articleId}/'),
    );
    return EducationArticle.fromJson(
      (response as Map<String, dynamic>)['article'] as Map<String, dynamic>,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RecipeColors.background,
      appBar: recipeAppBar(title: const RecipeBrandTitle(title: 'Edukasi')),
      body: FutureBuilder<EducationArticle>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const RecipeMessage(message: 'Memuat artikel...');
          }
          if (snapshot.hasError) {
            return RecipeMessage(
              message: 'Artikel gagal dimuat.',
              onRetry: () => setState(() => _future = _fetch()),
            );
          }
          final article = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RecipePanel(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RecipeTagPill(label: article.category),
                    const SizedBox(height: 10),
                    Text(article.title, style: RecipeText.heading),
                    const SizedBox(height: 8),
                    RecipeMetaLine(
                      color: RecipeColors.accent,
                      parts: [
                        '${article.readTimeMinutes} menit baca',
                        article.createdAt,
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(article.content, style: RecipeText.body),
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
