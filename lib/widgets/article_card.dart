import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/article.dart';
import '../screens/news_detail_screen.dart';
import '../state/app_scope.dart';
import '../utils/formatters.dart';
import 'news_image.dart';

/// Cartão de notícia: imagem, título, resumo, fonte e data de publicação.
///
/// [compact] = layout horizontal (listas em portrait);
/// caso contrário layout vertical (grelhas em landscape / ecrãs largos).
class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article, this.compact = true});

  final Article article;
  final bool compact;

  void _open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => NewsDetailScreen(article: article)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final date = Formatters.dateTime(article.publishedAt, s.languageCode);

    final title = Text(
      article.title,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
    );
    final summary = Text(
      article.description,
      maxLines: compact ? 2 : 3,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
    final meta = Row(
      children: [
        Icon(Icons.schedule, size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '$date · ${article.sourceName}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        _FavoriteIconButton(article: article),
      ],
    );

    final image = NewsImage(
      url: article.imageUrl,
      semanticLabel: s.newsImage(article.title),
      borderRadius: BorderRadius.circular(12),
    );

    final body = compact
        ? Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 110, height: 96, child: image),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, const SizedBox(height: 4), summary, meta],
                  ),
                ),
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(aspectRatio: 16 / 9, child: image),
                const SizedBox(height: 8),
                title,
                const SizedBox(height: 4),
                Expanded(child: summary),
                meta,
              ],
            ),
          );

    return Semantics(
      button: true,
      label: '${article.title}. ${article.sourceName}. $date',
      excludeSemantics: false,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(onTap: () => _open(context), child: body),
      ),
    );
  }
}

class _FavoriteIconButton extends StatelessWidget {
  const _FavoriteIconButton({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final s = AppStrings.of(context);
    final fav = controller.isFavorite(article);
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: fav ? s.removeFavorite : s.addFavorite,
      icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
          color: fav ? Colors.redAccent : null, size: 20),
      onPressed: () async {
        final added = await controller.toggleFavorite(article);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(added ? s.addedToFavorites : s.removedFromFavorites),
            duration: const Duration(seconds: 2),
          ));
      },
    );
  }
}

/// Lista (portrait) ou grelha (landscape/ecrãs largos) de notícias.
/// Devolve um sliver para ser usado dentro de CustomScrollView.
class ArticleSliverList extends StatelessWidget {
  const ArticleSliverList({super.key, required this.articles});

  final List<Article> articles;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        if (width < 600) {
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverList.separated(
              itemCount: articles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => ArticleCard(article: articles[i]),
            ),
          );
        }
        final columns = width >= 1100 ? 4 : (width >= 800 ? 3 : 2);
        // Altura dos cartões adaptada ao tamanho de texto do sistema.
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final cardWidth = (width - 24 - 12 * (columns - 1)) / columns;
        final cardHeight = cardWidth * 9 / 16 + 150 * textScale + 30;
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: cardHeight,
            ),
            itemCount: articles.length,
            itemBuilder: (_, i) => ArticleCard(article: articles[i], compact: false),
          ),
        );
      },
    );
  }
}
