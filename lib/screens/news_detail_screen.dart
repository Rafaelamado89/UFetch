import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/article.dart';
import '../state/app_scope.dart';
import '../utils/formatters.dart';
import '../utils/link_opener.dart';
import '../widgets/news_image.dart';

/// Detalhe de uma notícia: título, imagem, resumo, conteúdo, fonte, autor,
/// data/hora, ligação ao artigo original e botão de favorito.
class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key, required this.article});

  final Article article;

  Future<void> _toggleFavorite(BuildContext context) async {
    final s = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final added = await AppScope.read(context).toggleFavorite(article);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(added ? s.addedToFavorites : s.removedFromFavorites),
        duration: const Duration(seconds: 2),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final isFav = AppScope.of(context).isFavorite(article);
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;

    final favButton = IconButton(
      tooltip: isFav ? s.removeFavorite : s.addFavorite,
      icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.redAccent : null),
      onPressed: () => _toggleFavorite(context),
    );
    final openButton = IconButton(
      tooltip: s.openOriginal,
      icon: const Icon(Icons.open_in_new),
      onPressed: () => openLink(context, article.url),
    );

    final image = NewsImage(url: article.imageUrl, semanticLabel: s.newsImage(article.title));

    final fab = FloatingActionButton.extended(
      heroTag: null,
      onPressed: () => _toggleFavorite(context),
      icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
      label: Text(isFav ? s.removeFavorite : s.addFavorite),
    );

    if (landscape) {
      // Landscape: imagem à esquerda, texto à direita (sem perda de informação).
      return Scaffold(
        appBar: AppBar(
          title: Text(article.sourceName, overflow: TextOverflow.ellipsis),
          actions: [openButton, favButton],
        ),
        body: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(borderRadius: BorderRadius.circular(16), child: image),
                ),
              ),
              Expanded(
                flex: 3,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(0, 16, 16, 96),
                  child: _DetailBody(article: article),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: fab,
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: MediaQuery.sizeOf(context).width * 9 / 16,
            actions: [openButton, favButton],
            flexibleSpace: FlexibleSpaceBar(background: image),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            sliver: SliverToBoxAdapter(child: _DetailBody(article: article)),
          ),
        ],
      ),
      floatingActionButton: fab,
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final showNotice = article.contentTruncated || !article.hasContent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: SelectableText(
            article.title,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.2),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _InfoChip(icon: Icons.newspaper, label: '${s.source}: ${article.sourceName}'),
            if (article.hasAuthor) _InfoChip(icon: Icons.person_outline, label: '${s.author}: ${article.author}'),
            _InfoChip(
              icon: Icons.schedule,
              label: '${s.published}: ${Formatters.dateTime(article.publishedAt, s.languageCode)}',
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (article.description.isNotEmpty) ...[
          Text(s.summary, style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border(left: BorderSide(color: scheme.primary, width: 4)),
            ),
            child: SelectableText(
              article.description,
              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 20),
        ],
        Text(s.content, style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary)),
        const SizedBox(height: 6),
        SelectableText(
          article.hasContent ? article.content : s.noContent,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
        if (showNotice) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: scheme.onTertiaryContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(s.partialContent, style: TextStyle(color: scheme.onTertiaryContainer)),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => openLink(context, article.url),
          icon: const Icon(Icons.open_in_new),
          label: Text(s.openOriginal),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
      visualDensity: VisualDensity.compact,
    );
  }
}
