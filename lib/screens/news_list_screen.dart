import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../models/article.dart';
import '../models/news_category.dart';
import '../services/news_service.dart';
import '../services/prefs_service.dart';
import '../widgets/article_tile.dart';
import '../widgets/error_view.dart';
import 'news_detail_screen.dart';

/// Lista de notícias de uma categoria ou de uma pesquisa.
class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key, this.category, this.query});

  final NewsCategory? category;
  final String? query;

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final _service = NewsService();
  final _prefs = PrefsService();
  late final TextEditingController _searchController;

  String? _language;
  late Future<List<Article>> _newsFuture;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.query ?? '');
    _searchController.addListener(_onSearchChanged);
    _newsFuture = _loadNews();
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() => setState(() {});

  Future<List<Article>> _loadNews() async {
    final language = _language ??= await _prefs.loadNewsLanguage();
    final query = _searchController.text.trim();

    if (query.isNotEmpty) {
      return _service.search(query, language: language);
    }
    return _service.fetchTopHeadlines(
      category: widget.category?.id ?? 'general',
      language: language,
    );
  }

  void _refresh() => setState(() => _newsFuture = _loadNews());

  void _changeLanguage(String code) {
    setState(() {
      _language = code;
      _newsFuture = _loadNews();
    });
  }

  void _openArticle(Article article) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NewsDetailScreen(article: article)),
      );

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final title = widget.category?.label(strings) ?? strings.searchResults;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          PopupMenuButton<String>(
            tooltip: strings.filterLanguage,
            icon: const Icon(Icons.translate),
            initialValue: _language,
            onSelected: _changeLanguage,
            itemBuilder: (_) => [
              for (final code in ['pt', 'en'])
                PopupMenuItem(value: code, child: Text(strings.languageName(code))),
            ],
          ),
          IconButton(
            tooltip: strings.refresh,
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _refresh(),
              decoration: InputDecoration(
                labelText: strings.searchLabel,
                hintText: strings.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: strings.clear,
                        onPressed: () {
                          _searchController.clear();
                          _refresh();
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Article>>(
              future: _newsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(error: snapshot.error, onRetry: _refresh);
                }

                final articles = snapshot.data ?? [];
                if (articles.isEmpty) {
                  return Center(child: Text(strings.noResults));
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    _refresh();
                    try {
                      await _newsFuture;
                    } catch (_) {
                      // O erro é mostrado pelo FutureBuilder.
                    }
                  },
                  child: _buildList(articles),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Article> articles) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    // Landscape: duas colunas para aproveitar a largura.
    if (isLandscape) {
      return GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 110,
        ),
        itemCount: articles.length,
        itemBuilder: (_, index) => ArticleTile(
          article: articles[index],
          onTap: () => _openArticle(articles[index]),
        ),
      );
    }

    return ListView.separated(
      itemCount: articles.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, index) => ArticleTile(
        article: articles[index],
        onTap: () => _openArticle(articles[index]),
      ),
    );
  }
}
