import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:kosehat_mobile/config/api_config.dart';
import 'package:kosehat_mobile/models/education_article.dart';
import 'package:kosehat_mobile/screens/recipe_catalog_style.dart';

const articleCategories = ['Nutrisi', 'Anti-sisa', 'Anggaran', 'Gaya Hidup'];

class EducationArticleFormPage extends StatefulWidget {
  final int? articleId;

  const EducationArticleFormPage({super.key, this.articleId});

  @override
  State<EducationArticleFormPage> createState() =>
      _EducationArticleFormPageState();
}

class _EducationArticleFormPageState extends State<EducationArticleFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _readTimeController = TextEditingController(text: '5');
  final _snippetController = TextEditingController();
  final _contentController = TextEditingController();
  String _category = articleCategories.first;
  List<String> _categories = articleCategories;
  bool _loading = false;
  bool _saving = false;

  bool get _isEdit => widget.articleId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _loading = true;
      _load();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _readTimeController.dispose();
    _snippetController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = context.read<CookieRequest>();
    try {
      final response = await request.get(
        ApiConfig.url('/catalog/api/article/${widget.articleId}/'),
      );
      final article = EducationArticle.fromJson(
        (response as Map<String, dynamic>)['article'] as Map<String, dynamic>,
      );
      if (!mounted) return;
      setState(() {
        _titleController.text = article.title;
        _readTimeController.text = article.readTimeMinutes.toString();
        _snippetController.text = article.snippet;
        _contentController.text = article.content;
        _category = article.category;
        if (!articleCategories.contains(article.category)) {
          _categories = [...articleCategories, article.category];
        }
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      _showMessage('Artikel gagal dimuat.');
      Navigator.pop(context);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final request = context.read<CookieRequest>();
    final path = _isEdit
        ? '/catalog/api/article/update/${widget.articleId}/'
        : '/catalog/api/article/create/';
    try {
      final response = await request.postJson(
        ApiConfig.url(path),
        jsonEncode({
          'title': _titleController.text.trim(),
          'category': _category,
          'read_time_minutes': int.parse(_readTimeController.text.trim()),
          'snippet': _snippetController.text.trim(),
          'content': _contentController.text.trim(),
        }),
      );
      if (!mounted) return;
      if (response is Map && response['status'] == 'success') {
        _showMessage(response['message'].toString());
        Navigator.pop(context, true);
        return;
      }
      _showMessage('Gagal menyimpan artikel. Periksa kembali inputan Anda.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal menyimpan artikel. Periksa kembali inputan Anda.');
    }
    setState(() => _saving = false);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus artikel'),
        content: const Text('Apakah Anda yakin ingin menghapus artikel ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(foregroundColor: RecipeColors.olive),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    final request = context.read<CookieRequest>();
    try {
      final response = await request.post(
        ApiConfig.url('/catalog/api/article/delete/${widget.articleId}/'),
        {},
      );
      if (!mounted) return;
      if (response is Map && response['status'] == 'success') {
        _showMessage(response['message'].toString());
        Navigator.pop(context, true);
        return;
      }
      _showMessage('Gagal menghapus artikel.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal menghapus artikel.');
    }
    setState(() => _saving = false);
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  String? _required(String? value) {
    return (value == null || value.trim().isEmpty) ? 'Wajib diisi.' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RecipeColors.background,
      appBar: recipeAppBar(
        title: RecipeBrandTitle(
          title: _isEdit ? 'Edit Artikel' : 'Tambah Artikel',
        ),
      ),
      body: _loading
          ? const RecipeMessage(message: 'Memuat artikel...')
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  RecipePanel(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _titleController,
                          decoration: _decoration(
                            'Judul artikel',
                            hint: 'Contoh: Protein Murah Selain Ayam',
                          ),
                          validator: _required,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          decoration: _decoration('Kategori'),
                          items: [
                            for (final category in _categories)
                              DropdownMenuItem(
                                value: category,
                                child: Text(category),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _category = value ?? _category),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _readTimeController,
                          decoration: _decoration('Estimasi baca (menit)'),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final minutes = int.tryParse(value?.trim() ?? '');
                            if (minutes == null ||
                                minutes < 1 ||
                                minutes > 60) {
                              return 'Isi angka 1 sampai 60.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _snippetController,
                          decoration: _decoration(
                            'Ringkasan singkat',
                            hint: 'Ringkasan 1-2 kalimat...',
                          ),
                          maxLength: 300,
                          validator: _required,
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _contentController,
                          decoration: _decoration(
                            'Konten lengkap',
                            hint: 'Tuliskan isi edukasi selengkapnya...',
                          ),
                          minLines: 5,
                          maxLines: null,
                          validator: _required,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            if (_isEdit)
                              TextButton(
                                onPressed: _saving ? null : _delete,
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                                child: const Text('Hapus'),
                              ),
                            const Spacer(),
                            TextButton(
                              onPressed: _saving
                                  ? null
                                  : () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                foregroundColor: RecipeColors.textMuted,
                              ),
                              child: const Text('Batal'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: _saving ? null : _save,
                              style: FilledButton.styleFrom(
                                backgroundColor: RecipeColors.olive,
                              ),
                              child: const Text('Simpan Artikel'),
                            ),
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
