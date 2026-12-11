import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/news_service.dart';
import '../state/app_scope.dart';

/// Definições: idioma da interface, idioma das notícias, categorias e dados.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final newsLang = controller.newsLanguageFor(Localizations.localeOf(context));

    Widget header(String text, IconData icon) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Semantics(
            header: true,
            child: Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(text, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              ],
            ),
          ),
        );

    final uiOptions = <(String?, String)>[
      (null, s.systemLanguage),
      ('pt', 'Português'),
      ('en', 'English'),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.medium(title: Text(s.navSettings)),
          SliverList.list(
            children: [
              // ---------- Idioma da app ----------
              header(s.appLanguage, Icons.language),
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    for (final (code, label) in uiOptions)
                      ListTile(
                        leading: Icon(
                          controller.uiLanguage == code ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          color: controller.uiLanguage == code ? theme.colorScheme.primary : null,
                        ),
                        title: Text(label),
                        subtitle: code == null
                            ? Text(WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'pt' ? 'Português' : 'English')
                            : null,
                        selected: controller.uiLanguage == code,
                        onTap: () => controller.setUiLanguage(code),
                      ),
                  ],
                ),
              ),

              // ---------- Idioma das notícias ----------
              header(s.newsLanguage, Icons.translate),
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                child: ListTile(
                  title: Text(s.newsLanguage),
                  subtitle: Text(s.newsLanguageSubtitle),
                  trailing: DropdownButton<String>(
                    value: newsLang,
                    underline: const SizedBox.shrink(),
                    onChanged: (v) {
                      if (v != null) controller.setNewsLanguage(v);
                    },
                    items: [
                      for (final code in NewsService.languages)
                        DropdownMenuItem(value: code, child: Text(s.languageName(code))),
                    ],
                  ),
                ),
              ),

              // ---------- Categorias ----------
              header(s.visibleCategories, Icons.grid_view_rounded),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(s.categoriesHelp, style: theme.textTheme.bodySmall),
              ),
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                child: ReorderableListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  onReorder: controller.reorderCategory,
                  children: [
                    for (var i = 0; i < controller.categories.length; i++)
                      _CategorySwitchTile(key: ValueKey(controller.categories[i].id), index: i),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 4),
                  child: TextButton.icon(
                    onPressed: controller.resetCategories,
                    icon: const Icon(Icons.restart_alt),
                    label: Text(s.resetCategories),
                  ),
                ),
              ),

              // ---------- Dados ----------
              header(s.data, Icons.storage_outlined),
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.cloud_outlined),
                      title: Text(s.dataSource),
                      subtitle: Text(controller.newsService.isDemo ? s.demoMode : s.liveMode),
                    ),
                    ListTile(
                      leading: const Icon(Icons.favorite_border),
                      title: Text(s.navFavorites),
                      subtitle: Text(s.savedCount(controller.favorites.length)),
                      trailing: IconButton(
                        tooltip: s.clearFavorites,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: controller.favorites.isEmpty ? null : () => _confirmClear(context),
                      ),
                    ),
                  ],
                ),
              ),

              // ---------- Sobre ----------
              header(s.about, Icons.info_outline),
              Card(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 32),
                child: ListTile(
                  leading: const Icon(Icons.bolt_rounded),
                  title: const Text('U-Fetch 1.0.0'),
                  subtitle: Text(s.aboutBody),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final s = AppStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.clearFavorites),
        content: Text(s.clearFavoritesQuestion),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.confirm)),
        ],
      ),
    );
    if (ok == true && context.mounted) await AppScope.read(context).clearFavorites();
  }
}

class _CategorySwitchTile extends StatelessWidget {
  const _CategorySwitchTile({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final controller = AppScope.of(context);
    final c = controller.categories[index];
    return ListTile(
      leading: ReorderableDragStartListener(
        index: index,
        child: const Icon(Icons.drag_handle),
      ),
      title: Row(
        children: [
          Icon(c.icon, color: c.color, size: 20),
          const SizedBox(width: 10),
          Flexible(child: Text(c.name(s.languageCode))),
        ],
      ),
      trailing: Switch(
        value: c.visible,
        onChanged: (v) async {
          final messenger = ScaffoldMessenger.of(context);
          final ok = await controller.setCategoryVisible(c.id, v);
          if (!ok) messenger.showSnackBar(SnackBar(content: Text(s.atLeastOneCategory)));
        },
      ),
    );
  }
}
