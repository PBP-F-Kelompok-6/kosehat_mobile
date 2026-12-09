import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/education_article.dart';
import 'package:kosehat_mobile/screens/education_article_form_page.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';

class EducationArticleList extends StatefulWidget {
  const EducationArticleList({super.key});

  @override
  State<EducationArticleList> createState() => _EducationArticleListState();
}

class _EducationArticleListState extends State<EducationArticleList> {
  late Future<({bool isEditor, List<EducationArticle> articles})> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<({bool isEditor, List<EducationArticle> articles})> _fetch() async {
    final request = context.read<CookieRequest>();
    final response = await request.get(
      ApiConfig.url('/catalog/api/articles/'),
    ) as Map<String, dynamic>;
    return (
      isEditor: response['is_editor'] == true,
      articles: (response['articles'] as List<dynamic>)
          .map((e) => EducationArticle.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> _openForm({int? articleId}) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EducationArticleFormPage(articleId: articleId),
      ),
    );
    if (changed == true && mounted) {
      setState(() => _future = _fetch());
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<({bool isEditor, List<EducationArticle> articles})>(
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
        final articles = snapshot.data!.articles;
        final isEditor = snapshot.data!.isEditor;
        if (articles.isEmpty && !isEditor) {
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
                      if (isEditor) ...[
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: Material(
                            color: RecipeColors.olive,
                            borderRadius: BorderRadius.circular(10),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.add,
                                size: 20,
                                color: Colors.white,
                              ),
                              tooltip: 'Tambah Artikel Baru',
                              onPressed: () => _openForm(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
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
                  if (articles.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Belum ada artikel.',
                        style: RecipeText.muted,
                      ),
                    ),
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
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    articles[index].title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: RecipeColors.textDark,
                                    ),
                                  ),
                                ),
                                if (isEditor)
                                  SizedBox(
                                    width: 32,
                                    height: 32,
                                    child: IconButton(
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                        color: RecipeColors.olive,
                                      ),
                                      tooltip: 'Edit Artikel',
                                      onPressed: () => _openForm(
                                        articleId: articles[index].id,
                                      ),
                                    ),
                                  ),
                              ],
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
