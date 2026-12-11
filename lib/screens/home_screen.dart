import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../models/article.dart';
import '../services/news_service.dart';
import '../services/prefs_service.dart';
import '../widgets/article_tile.dart';
import '../widgets/error_view.dart';
import 'news_detail_screen.dart';
import 'news_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = NewsService();
  final _prefs = PrefsService();
  final _searchController = TextEditingController();

  late Future<List<Article>> _newsFuture;

  @override
  void initState() {
    super.initState();
    _newsFuture = _loadNews();
    // Reconstrói para mostrar/esconder o botão de limpar.
    _searchController.addListener(_onSearchChanged);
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
    final language = await _prefs.loadNewsLanguage();
    return _service.fetchTopHeadlines(language: language);
  }

  void _refresh() => setState(() => _newsFuture = _loadNews());

  void _search(String text) {
    final query = text.trim();
    if (query.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NewsListScreen(query: query)),
    );
  }

  void _openArticle(Article article) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NewsDetailScreen(article: article)),
      );

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appName),
        actions: [
          IconButton(
            tooltip: strings.refresh,
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Article>>(
        future: _newsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error, onRetry: _refresh);
          }

          final articles = snapshot.data ?? [];
          final featured = articles.take(3).toList();
          final latest = articles.skip(3).toList();

          final isLandscape =
              MediaQuery.orientationOf(context) == Orientation.landscape;

          if (isLandscape) {
            return Row(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildHeader(strings),
                      const SizedBox(height: 12),
                      _buildSearchField(strings),
                      _buildSectionTitle(strings.featured),
                      _buildFeatured(featured, strings),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _buildLatestList(latest, strings)),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildHeader(strings),
              const SizedBox(height: 12),
              _buildSearchField(strings),
              _buildSectionTitle(strings.featured),
              _buildFeatured(featured, strings),
              _buildSectionTitle(strings.latest),
              if (latest.isEmpty) Text(strings.noResults),
              for (final article in latest) ...[
                ArticleTile(
                  article: article,
                  onTap: () => _openArticle(article),
                ),
                const Divider(height: 1),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(AppStrings strings) => Row(
        children: [
          Icon(
            Icons.newspaper,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
            semanticLabel: strings.logo,
          ),
          const SizedBox(width: 12),
          Text(
            strings.appName,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ],
      );

  Widget _buildSearchField(AppStrings strings) => TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onSubmitted: _search,
        decoration: InputDecoration(
          labelText: strings.searchLabel,
          hintText: strings.searchHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  tooltip: strings.clear,
                  onPressed: _searchController.clear,
                  icon: const Icon(Icons.clear),
                ),
        ),
      );

  Widget _buildSectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      );

  Widget _buildFeatured(List<Article> featured, AppStrings strings) {
    if (featured.isEmpty) return Text(strings.noResults);

    return SizedBox(
      height: 220,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: featured.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          final article = featured[index];
          return SizedBox(
            width: 260,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _openArticle(article),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    newsImage(article.image, height: 120),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          article.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        article.formattedDate,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLatestList(List<Article> latest, AppStrings strings) {
    if (latest.isEmpty) return Center(child: Text(strings.noResults));

    return ListView.separated(
      itemCount: latest.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, index) => ArticleTile(
        article: latest[index],
        onTap: () => _openArticle(latest[index]),
      ),
    );
  }
}
