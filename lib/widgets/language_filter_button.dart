import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/news_service.dart';

/// Botão na AppBar para filtrar as notícias por idioma.
class LanguageFilterButton extends StatelessWidget {
  const LanguageFilterButton({super.key, required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return PopupMenuButton<String>(
      tooltip: '${s.newsLanguage}: ${s.languageName(selected)}',
      initialValue: selected,
      onSelected: onSelected,
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.translate),
          const SizedBox(width: 4),
          Text(selected.isEmpty ? '*' : selected.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
      itemBuilder: (_) => [
        for (final code in NewsService.languages)
          CheckedPopupMenuItem<String>(
            value: code,
            checked: code == selected,
            child: Text(s.languageName(code)),
          ),
      ],
    );
  }
}
