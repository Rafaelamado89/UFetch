import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/article.dart';
import '../models/news_category.dart';
import '../state/app_scope.dart';
import '../widgets/article_card.dart';
import '../widgets/language_filter_button.dart';
import '../widgets/state_views.dart';

/// Lista de notícias de uma categoria, ou pesquisa global por palavras-chave.
/// Permite atualizar (pull-to-refresh / botão), pesquisar e filtrar por idioma.
class NewsListScreen extends StatefulWidget {
  const NewsListScreen.category({super.key, required String this.categoryId}) : isSearch = false;

  const NewsListScreen.search({super.key})
      : categoryId = null,
        isSearch = true;

  final String? categoryId;
  final bool isSearch;

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Future<List<Article>>? _future;
  String? _lang;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lang == null) {
      // Idioma inicial = preferência das Definições; depois pode ser mudado aqui.
      _lang = AppScope.read(context).newsLanguageFor(Localizations.localeOf(context));
      _future = _fetch();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Article>>? _fetch() {
    final service = AppScope.read(context).newsService;
    if (widget.isSearch) {
      if (_query.isEmpty) return null;
      return service.search(query: _query, lang: _lang);
    }
    return service.topHeadlines(category: widget.categoryId!, lang: _lang, query: _query);
  }

  void _load() {
    setState(() {
      _future = _fetch();
    });
  }

  Future<void> _refresh() async {
    _load();
    try {
      await _future;
    } catch (_) {}
  }

  void _submit(String value) {
    FocusScope.of(context).unfocus();
    _query = value.trim();
    _load();
  }

  void _clear() {
    _searchController.clear();
    _submit('');
  }

  NewsCategory? _category(BuildContext context) {
    if (widget.categoryId == null) return null;
    for (final c in AppScope.of(context).categories) {
      if (c.id == widget.categoryId) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final category = _category(context);
    final title = widget.isSearch ? s.searchTitle : (category?.name(s.languageCode) ?? s.latest);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Article>>(
          future: _future,
          builder: (context, snapshot) {
            final slivers = <Widget>[
              SliverAppBar(
                pinned: true,
                title: Row(
                  children: [
                    if (category != null) ...[
                      Icon(category.icon, color: category.color),
                      const SizedBox(width: 8),
                    ],
                    Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
                  ],
                ),
                actions: [
                  LanguageFilterButton(
                    selected: _lang ?? '',
                    onSelected: (code) {
                      _lang = code;
                      _load();
                    },
                  ),
                  IconButton(tooltip: s.refresh, icon: const Icon(Icons.refresh), onPressed: _load),
                ],
              ),
              SliverToBoxAdapter(child: _searchField(s, category)),
            ];

            if (_future == null) {
              slivers.add(SliverFillRemaining(
                hasScrollBody: false,
                child: MessageView(icon: Icons.manage_search, title: s.searchTitle, message: s.searchPrompt),
              ));
            } else if (snapshot.connectionState != ConnectionState.done) {
              slivers.add(const SliverFillRemaining(hasScrollBody: false, child: LoadingView()));
            } else if (snapshot.hasError) {
              slivers.add(SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorView(error: snapshot.error!, onRetry: _load),
              ));
            } else {
              final articles = snapshot.data ?? const <Article>[];
              if (articles.isEmpty) {
                slivers.add(SliverFillRemaining(
                  hasScrollBody: false,
                  child: MessageView(
                    icon: Icons.search_off_rounded,
                    title: _query.isEmpty ? s.noResults : s.noResultsFor(_query),
                    message: s.tryOtherTerms,
                    actionLabel: _query.isEmpty ? s.refresh : s.clearSearch,
                    actionIcon: _query.isEmpty ? Icons.refresh : Icons.clear,
                    onAction: _query.isEmpty ? _load : _clear,
                  ),
                ));
              } else {
                slivers.addAll([
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          s.resultsCount(articles.length),
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),
                  ),
                  ArticleSliverList(articles: articles),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ]);
              }
            }

            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: slivers,
            );
          },
        ),
      ),
    );
  }

  Widget _searchField(AppStrings s, NewsCategory? category) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _searchController,
        builder: (context, value, _) => TextField(
          controller: _searchController,
          autofocus: widget.isSearch,
          textInputAction: TextInputAction.search,
          onSubmitted: _submit,
          decoration: InputDecoration(
            hintText: category != null ? s.searchInCategory(category.name(s.languageCode)) : s.searchHint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(tooltip: s.clearSearch, icon: const Icon(Icons.clear), onPressed: _clear),
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
          ),
        ),
      ),
    );
  }
}
