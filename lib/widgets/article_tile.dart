import 'package:flutter/material.dart';

import '../models/article.dart';

/// Imagem de uma notícia, com alternativa quando não existe ou falha.
Widget newsImage(String url, {double? height, String? semanticLabel}) {
  Widget placeholder() => Container(
        height: height,
        color: Colors.grey.shade300,
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined),
      );

  if (url.isEmpty) return placeholder();

  return Image.network(
    url,
    height: height,
    width: double.infinity,
    fit: BoxFit.cover,
    semanticLabel: semanticLabel,
    errorBuilder: (_, __, ___) => placeholder(),
  );
}

/// Linha de uma lista de notícias: imagem, título, resumo e data.
class ArticleTile extends StatelessWidget {
  const ArticleTile({
    super.key,
    required this.article,
    required this.onTap,
    this.trailing,
  });

  final Article article;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(width: 80, height: 60, child: newsImage(article.image)),
        ),
        title: Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${article.description}\n${article.formattedDate}',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: trailing,
        onTap: onTap,
      );
}
