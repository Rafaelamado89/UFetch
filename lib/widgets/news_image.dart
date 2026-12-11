import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

/// Imagem de rede com placeholder de carregamento e de erro.
class NewsImage extends StatelessWidget {
  const NewsImage({
    super.key,
    required this.url,
    required this.semanticLabel,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  final String? url;
  final String semanticLabel;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget placeholder({required bool loading}) => Container(
          color: scheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(
                  Icons.image_not_supported_outlined,
                  color: scheme.onSurfaceVariant,
                  semanticLabel: AppStrings.of(context).imageUnavailable,
                ),
        );

    final image = (url == null || url!.isEmpty)
        ? placeholder(loading: false)
        : Image.network(
            url!,
            fit: fit,
            semanticLabel: semanticLabel,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : placeholder(loading: true),
            errorBuilder: (context, error, stack) => placeholder(loading: false),
          );

    return ClipRRect(borderRadius: borderRadius, child: image);
  }
}
