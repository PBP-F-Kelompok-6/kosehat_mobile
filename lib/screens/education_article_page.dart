import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/education_article.dart';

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
          return const Center(child: Text('Memuat artikel...'));
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Artikel gagal dimuat.'),
                TextButton(
                  onPressed: () => setState(() => _future = _fetch()),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }
        final articles = snapshot.data!;
        if (articles.isEmpty) {
          return const Center(child: Text('Belum ada artikel.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: articles.length,
          itemBuilder: (context, index) {
            final article = articles[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(article.title),
                subtitle: Text(
                  '${article.category} · ${article.readTimeMinutes} menit baca\n${article.snippet}',
                ),
                isThreeLine: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        EducationArticleDetailPage(articleId: article.id),
                  ),
                ),
              ),
            );
          },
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
      appBar: AppBar(
        title: const Text('Edukasi'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<EducationArticle>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: Text('Memuat artikel...'));
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Artikel gagal dimuat.'),
                  TextButton(
                    onPressed: () => setState(() => _future = _fetch()),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }
          final article = snapshot.data!;
          final textTheme = Theme.of(context).textTheme;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(article.title, style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                '${article.category} · ${article.readTimeMinutes} menit baca · ${article.createdAt}',
              ),
              const SizedBox(height: 16),
              Text(article.content),
            ],
          );
        },
      ),
    );
  }
}
