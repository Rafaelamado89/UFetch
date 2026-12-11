import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/article.dart';
import '../models/news_category.dart';
import '../state/app_scope.dart';
import '../widgets/app_logo.dart';
import '../widgets/article_card.dart';
import '../widgets/featured_carousel.dart';
import '../widgets/state_views.dart';
import 'news_list_screen.dart';

/// Ecrã inicial: nome da app, destaques, últimas notícias e atalhos para
/// categorias e favoritos.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});

  /// Muda de separador na navegação principal (1 = Categorias, 2 = Favoritos).
  final ValueChanged<int> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _featuredCount = 4;

  Future<List<Article>>? _future;
  String? _lang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Recarrega quando o idioma das notícias muda nas Definições.
    final lang = AppScope.of(context).newsLanguageFor(Localizations.localeOf(context));
    if (lang != _lang) {
      _lang = lang;
      _future = _fetch();
    }
  }

  Future<List<Article>> _fetch() =>
      AppScope.read(context).newsService.topHeadlines(category: 'general', lang: _lang);

  void _load() {
    setState(() {
      _future = _fetch();
    });
  }

  Future<void> _refresh() async {
    _load();
    try {
      await _future;
    } catch (_) {
      // O erro é apresentado pelo FutureBuilder.
    }
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NewsListScreen.search()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final controller = AppScope.of(context);
    final size = MediaQuery.sizeOf(context);
    final landscape = size.width > size.height;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Article>>(
          future: _future,
          builder: (context, snapshot) {
            final slivers = <Widget>[
              SliverAppBar(
                pinned: true,
                expandedHeight: landscape ? null : 150,
                title: landscape ? const AppLogo(size: 28) : null,
                flexibleSpace: landscape ? null : const _HomeFlexibleSpace(),
                actions: [
                  IconButton(tooltip: s.searchTitle, icon: const Icon(Icons.search), onPressed: _openSearch),
                  IconButton(tooltip: s.refresh, icon: const Icon(Icons.refresh), onPressed: _load),
                ],
              ),
              if (controller.newsService.isDemo) SliverToBoxAdapter(child: _DemoBanner(text: s.demoBanner)),
              SliverToBoxAdapter(
                child: _QuickAccess(
                  favoritesCount: controller.favorites.length,
                  onCategories: () => widget.onNavigate(1),
                  onFavorites: () => widget.onNavigate(2),
                ),
              ),
              SliverToBoxAdapter(child: _CategoryChips(categories: controller.visibleCategories)),
            ];

            if (snapshot.connectionState != ConnectionState.done) {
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
                    icon: Icons.feed_outlined,
                    title: s.noResults,
                    message: s.tryOtherTerms,
                    actionLabel: s.refresh,
                    onAction: _load,
                  ),
                ));
              } else {
                final featured = articles.take(_featuredCount).toList();
                final latest = articles.skip(_featuredCount).toList()
                  ..sort((a, b) => (b.publishedAt ?? DateTime(0)).compareTo(a.publishedAt ?? DateTime(0)));
                final carouselHeight = landscape
                    ? (size.height * 0.6).clamp(180.0, 320.0).toDouble()
                    : (size.width * 0.62).clamp(200.0, 320.0).toDouble();

                slivers.addAll([
                  _SectionHeader(title: s.featured, icon: Icons.local_fire_department_outlined),
                  SliverToBoxAdapter(child: FeaturedCarousel(articles: featured, height: carouselHeight)),
                  if (latest.isNotEmpty) ...[
                    _SectionHeader(
                      title: s.latest,
                      icon: Icons.bolt_outlined,
                      actionLabel: s.seeAll,
                      onAction: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => const NewsListScreen.category(categoryId: 'general'),
                      )),
                    ),
                    ArticleSliverList(articles: latest),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ]);
              }
            }

            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: slivers,
            );
          },
        ),
      ),
    );
  }
}

/// Cabeçalho expansível: mostra o cabeçalho completo quando expandido e
/// apenas o logótipo na barra quando colapsado.
class _HomeFlexibleSpace extends StatelessWidget {
  const _HomeFlexibleSpace();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final collapsedHeight = kToolbarHeight + MediaQuery.paddingOf(context).top;
        final collapsed = constraints.maxHeight <= collapsedHeight + 12;
        return FlexibleSpaceBar(
          collapseMode: CollapseMode.parallax,
          title: collapsed ? const AppLogo(size: 24) : null,
          background: const _HomeHeader(),
        );
      },
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = AppStrings.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.tertiaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppLogo(size: 40),
              const SizedBox(height: 6),
              Text(
                s.tagline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: scheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: scheme.onSecondaryContainer))),
        ],
      ),
    );
  }
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess({required this.favoritesCount, required this.onCategories, required this.onFavorites});

  final int favoritesCount;
  final VoidCallback onCategories;
  final VoidCallback onFavorites;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: _QuickCard(
              icon: Icons.grid_view_rounded,
              title: s.exploreCategories,
              color: scheme.primary,
              onTap: onCategories,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _QuickCard(
              icon: Icons.favorite,
              title: s.myFavorites,
              subtitle: s.savedCount(favoritesCount),
              color: Colors.redAccent,
              onTap: onFavorites,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.icon, required this.title, required this.color, required this.onTap, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withAlpha(30),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                    if (subtitle != null)
                      Text(subtitle!, style: theme.textTheme.labelSmall),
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

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.categories});

  final List<NewsCategory> categories;

  @override
  Widget build(BuildContext context) {
    final lang = AppStrings.of(context).languageCode;
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = categories[i];
          return ActionChip(
            avatar: Icon(c.icon, size: 18, color: c.color),
            label: Text(c.name(lang)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => NewsListScreen.category(categoryId: c.id),
            )),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon, this.actionLabel, this.onAction});

  final String title;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 8, 10),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
            ),
            if (actionLabel != null) TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
  }
}
