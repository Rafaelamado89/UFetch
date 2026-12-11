import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../models/article.dart';
import '../services/favorites_service.dart';
import '../widgets/article_tile.dart';
import '../widgets/error_view.dart';
import 'news_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _favorites = FavoritesService();
  late Future<List<Article>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _favoritesFuture = _favorites.loadFavorites();
  }

  void _reload() =>
      setState(() => _favoritesFuture = _favorites.loadFavorites());

  Future<void> _remove(Article article) async {
    try {
      await _favorites.removeFavorite(article);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.of(context).firebaseError)),
      );
    }
    _reload();
  }

  Future<void> _open(Article article) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NewsDetailScreen(article: article)),
    );
    // Pode ter sido removido no detalhe.
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navFavorites),
        actions: [
          IconButton(
            tooltip: strings.refresh,
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Article>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error, onRetry: _reload);
          }

          final favorites = snapshot.data ?? [];
          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.favorite_border, size: 48),
                  const SizedBox(height: 8),
                  Text(strings.noFavorites),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: favorites.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, index) {
              final article = favorites[index];
              return ArticleTile(
                article: article,
                onTap: () => _open(article),
                trailing: IconButton(
                  tooltip: strings.removeFavorite,
                  onPressed: () => _remove(article),
                  icon: const Icon(Icons.delete_outline),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
