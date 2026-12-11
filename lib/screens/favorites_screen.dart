import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/article.dart';
import '../state/app_scope.dart';
import '../widgets/article_card.dart';
import '../widgets/state_views.dart';

/// Favoritos guardados localmente (disponíveis offline e entre sessões).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final s = AppStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_forever_outlined),
        title: Text(s.clearFavorites),
        content: Text(s.clearFavoritesQuestion),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.confirm)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await AppScope.read(context).clearFavorites();
    }
  }

  void _remove(BuildContext context, Article article, int index) {
    final s = AppStrings.of(context);
    final controller = AppScope.read(context);
    controller.toggleFavorite(article);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(s.removedFromFavorites),
        action: SnackBarAction(label: s.undo, onPressed: () => controller.restoreFavorite(article, index)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final favorites = AppScope.of(context).favorites;
    final wide = MediaQuery.sizeOf(context).width >= 600;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.medium(
            title: Text(s.navFavorites),
            actions: [
              if (favorites.isNotEmpty)
                IconButton(
                  tooltip: s.clearFavorites,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => _confirmClear(context),
                ),
            ],
          ),
          if (favorites.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: MessageView(
                icon: Icons.favorite_border,
                title: s.favoritesEmptyTitle,
                message: s.favoritesEmptyBody,
              ),
            )
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  '${s.resultsCount(favorites.length)}${wide ? '' : ' · ${s.swipeToRemove}'}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
            if (wide)
              // Landscape / ecrãs largos: grelha (remoção pelo ícone de coração).
              ArticleSliverList(articles: favorites)
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverList.separated(
                  itemCount: favorites.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final article = favorites[i];
                    return Dismissible(
                      key: ValueKey('fav-${article.id}'),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => _remove(context, article, i),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.delete_outline,
                            color: Theme.of(context).colorScheme.onErrorContainer,
                            semanticLabel: s.removeFavorite),
                      ),
                      child: ArticleCard(article: article),
                    );
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ],
      ),
    );
  }
}
