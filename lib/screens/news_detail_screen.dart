import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_strings.dart';
import '../models/article.dart';
import '../services/favorites_service.dart';
import '../widgets/article_tile.dart';

class NewsDetailScreen extends StatefulWidget {
  const NewsDetailScreen({super.key, required this.article});

  final Article article;

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  final _favorites = FavoritesService();
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    try {
      final favorite = await _favorites.isFavorite(widget.article);
      if (mounted) setState(() => _isFavorite = favorite);
    } catch (error) {
      debugPrint('Erro ao ler favorito: $error');
    }
  }

  Future<void> _toggleFavorite() async {
    final strings = AppStrings.of(context);
    try {
      final favorite = await _favorites.toggleFavorite(widget.article);
      if (!mounted) return;

      setState(() => _isFavorite = favorite);
      _showMessage(favorite ? strings.addedFavorite : strings.removedFavorite);
    } catch (_) {
      _showMessage(strings.firebaseError);
    }
  }

  Future<void> _openOriginal() async {
    final strings = AppStrings.of(context);
    final uri = Uri.tryParse(widget.article.url);

    try {
      final opened = uri != null &&
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) _showMessage(strings.openError);
    } catch (_) {
      _showMessage(strings.openError);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final article = widget.article;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final image = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: newsImage(article.image, height: 220, semanticLabel: article.title),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(article.source.isEmpty ? strings.news : article.source),
        actions: [
          IconButton(
            tooltip: _isFavorite ? strings.removeFavorite : strings.addFavorite,
            onPressed: _toggleFavorite,
            icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
          ),
        ],
      ),
      body: isLandscape
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: image,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _buildInfo(strings),
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  image,
                  const SizedBox(height: 16),
                  _buildInfo(strings),
                ],
              ),
            ),
    );
  }

  Widget _buildInfo(AppStrings strings) {
    final article = widget.article;
    final textTheme = Theme.of(context).textTheme;
    final hasContent =
        article.content.isNotEmpty && article.content != article.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(article.title, style: textTheme.titleLarge),
        ),
        const SizedBox(height: 8),
        if (article.source.isNotEmpty)
          Text('${strings.source}: ${article.source}', style: textTheme.bodySmall),
        if (article.author.isNotEmpty)
          Text('${strings.author}: ${article.author}', style: textTheme.bodySmall),
        Text('${strings.published}: ${article.formattedDate}',
            style: textTheme.bodySmall),
        const SizedBox(height: 16),
        Text(article.description, style: textTheme.bodyLarge),
        const SizedBox(height: 12),
        Text(hasContent ? article.content : strings.contentUnavailable),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: article.url.isEmpty ? null : _openOriginal,
          icon: const Icon(Icons.open_in_new),
          label: Text(strings.openOriginal),
        ),
      ],
    );
  }
}
