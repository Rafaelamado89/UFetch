import 'package:flutter/material.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context));

  bool get isPt => locale.languageCode.toLowerCase() == 'pt';

  String get appName => 'U-Fetch';
  String get logo => isPt ? 'Logótipo U-Fetch' : 'U-Fetch logo';

  // Navegação
  String get navHome => isPt ? 'Início' : 'Home';
  String get navCategories => isPt ? 'Categorias' : 'Categories';
  String get navFavorites => isPt ? 'Favoritos' : 'Favourites';
  String get navSettings => isPt ? 'Definições' : 'Settings';

  // Início e listas
  String get featured => isPt ? 'Destaques' : 'Featured';
  String get latest => isPt ? 'Últimas notícias' : 'Latest news';
  String get searchLabel => isPt ? 'Pesquisar notícias' : 'Search news';
  String get searchHint =>
      isPt ? 'Ex.: futebol, economia...' : 'E.g. football, economy...';
  String get searchResults => isPt ? 'Resultados' : 'Search results';
  String get clear => isPt ? 'Limpar pesquisa' : 'Clear search';
  String get refresh => isPt ? 'Atualizar' : 'Refresh';
  String get retry => isPt ? 'Tentar novamente' : 'Try again';
  String get noResults =>
      isPt ? 'Não foram encontradas notícias.' : 'No news found.';
  String get filterLanguage =>
      isPt ? 'Filtrar por idioma' : 'Filter by language';

  // Detalhe
  String get news => isPt ? 'Notícia' : 'News';
  String get source => isPt ? 'Fonte' : 'Source';
  String get author => isPt ? 'Autor' : 'Author';
  String get published => isPt ? 'Publicado' : 'Published';
  String get openOriginal =>
      isPt ? 'Abrir notícia original' : 'Open original article';
  String get openError =>
      isPt ? 'Não foi possível abrir a ligação.' : 'Could not open the link.';
  String get contentUnavailable => isPt
      ? 'Conteúdo completo indisponível. Abre a notícia original para ler mais.'
      : 'Full content unavailable. Open the original article to read more.';

  // Favoritos
  String get addFavorite =>
      isPt ? 'Adicionar aos favoritos' : 'Add to favourites';
  String get removeFavorite =>
      isPt ? 'Remover dos favoritos' : 'Remove from favourites';
  String get addedFavorite =>
      isPt ? 'Adicionada aos favoritos.' : 'Added to favourites.';
  String get removedFavorite =>
      isPt ? 'Removida dos favoritos.' : 'Removed from favourites.';
  String get noFavorites =>
      isPt ? 'Ainda não tens favoritos.' : 'You have no favourites yet.';

  // Definições
  String get appLanguage => isPt ? 'Idioma da aplicação' : 'App language';
  String get newsLanguage => isPt ? 'Idioma das notícias' : 'News language';
  String get visibleCategories =>
      isPt ? 'Categorias visíveis' : 'Visible categories';
  String get noCategories => isPt
      ? 'Todas as categorias estão escondidas. Ativa-as nas Definições.'
      : 'All categories are hidden. Enable them in Settings.';

  // Erros
  String get loadError =>
      isPt ? 'Erro ao carregar notícias' : 'Error loading news';
  String get noInternet => isPt
      ? 'Sem ligação à Internet ou serviço indisponível.'
      : 'No Internet connection or service unavailable.';
  String get timeoutError => isPt
      ? 'O servidor demorou demasiado a responder.'
      : 'The server took too long to respond.';
  String get invalidResponse =>
      isPt ? 'Resposta inválida do servidor.' : 'Invalid server response.';
  String get firebaseError => isPt
      ? 'Erro ao comunicar com o Firebase.'
      : 'Error communicating with Firebase.';
  String get missingKey => isPt
      ? 'Falta a chave da API. Corre com --dart-define-from-file=env.json'
      : 'Missing API key. Run with --dart-define-from-file=env.json';

  String languageName(String code) => switch (code) {
        'pt' => 'Português',
        'en' => 'English',
        _ => code,
      };
}
