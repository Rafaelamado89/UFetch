import 'package:flutter/material.dart';

import '../services/news_exception.dart';

/// Textos da interface em Português e Inglês.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static AppStrings of(BuildContext context) => AppStrings(Localizations.localeOf(context));

  bool get _isPt => locale.languageCode.toLowerCase() == 'pt';
  String get languageCode => _isPt ? 'pt' : 'en';

  // Geral
  String get appName => 'U-Fetch';
  String get tagline => _isPt ? 'As notícias que importam, num só lugar' : 'The news that matters, in one place';
  String get retry => _isPt ? 'Tentar novamente' : 'Try again';
  String get refresh => _isPt ? 'Atualizar' : 'Refresh';
  String get cancel => _isPt ? 'Cancelar' : 'Cancel';
  String get confirm => _isPt ? 'Confirmar' : 'Confirm';
  String get undo => _isPt ? 'Anular' : 'Undo';
  String get loading => _isPt ? 'A carregar notícias…' : 'Loading news…';
  String get back => _isPt ? 'Voltar' : 'Back';

  // Navegação
  String get navHome => _isPt ? 'Início' : 'Home';
  String get navCategories => _isPt ? 'Categorias' : 'Categories';
  String get navFavorites => _isPt ? 'Favoritos' : 'Favourites';
  String get navSettings => _isPt ? 'Definições' : 'Settings';

  // Home
  String get featured => _isPt ? 'Em destaque' : 'Featured';
  String get latest => _isPt ? 'Últimas notícias' : 'Latest news';
  String get seeAll => _isPt ? 'Ver todas' : 'See all';
  String get demoBanner => _isPt
      ? 'Modo demonstração: notícias de exemplo. Define a GNEWS_API_KEY para dados reais.'
      : 'Demo mode: sample news. Set GNEWS_API_KEY to get real data.';
  String get exploreCategories => _isPt ? 'Explorar categorias' : 'Explore categories';
  String get myFavorites => _isPt ? 'Os meus favoritos' : 'My favourites';
  String savedCount(int n) => _isPt ? '$n guardada${n == 1 ? '' : 's'}' : '$n saved';

  // Categorias / Lista
  String get categoriesSubtitle => _isPt ? 'Escolhe um tema para ver as notícias' : 'Pick a topic to browse the news';
  String get searchHint => _isPt ? 'Pesquisar notícias…' : 'Search news…';
  String searchInCategory(String c) => _isPt ? 'Pesquisar em $c…' : 'Search in $c…';
  String get searchTitle => _isPt ? 'Pesquisar' : 'Search';
  String get searchPrompt => _isPt ? 'Escreve uma palavra-chave para pesquisar notícias.' : 'Type a keyword to search for news.';
  String get noResults => _isPt ? 'Não foram encontradas notícias.' : 'No news found.';
  String noResultsFor(String q) => _isPt ? 'Sem resultados para "$q".' : 'No results for "$q".';
  String get tryOtherTerms => _isPt ? 'Experimenta outras palavras ou outro idioma.' : 'Try other words or another language.';
  String get clearSearch => _isPt ? 'Limpar pesquisa' : 'Clear search';
  String get newsLanguage => _isPt ? 'Idioma das notícias' : 'News language';
  String resultsCount(int n) => _isPt ? '$n notícia${n == 1 ? '' : 's'}' : '$n article${n == 1 ? '' : 's'}';

  String languageName(String code) {
    switch (code) {
      case '':
        return _isPt ? 'Todos os idiomas' : 'All languages';
      case 'pt':
        return 'Português';
      case 'en':
        return 'English';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      case 'it':
        return 'Italiano';
      default:
        return code.toUpperCase();
    }
  }

  // Detalhe
  String get source => _isPt ? 'Fonte' : 'Source';
  String get author => _isPt ? 'Autor' : 'Author';
  String get published => _isPt ? 'Publicado' : 'Published';
  String get summary => _isPt ? 'Resumo' : 'Summary';
  String get content => _isPt ? 'Conteúdo' : 'Content';
  String get openOriginal => _isPt ? 'Ler artigo original' : 'Read original article';
  String get partialContent => _isPt
      ? 'O conteúdo completo não está disponível na API. Abre o artigo original para o ler na íntegra.'
      : 'The full content is not available from the API. Open the original article to read it in full.';
  String get noContent => _isPt ? 'Sem conteúdo disponível.' : 'No content available.';
  String get addFavorite => _isPt ? 'Adicionar aos favoritos' : 'Add to favourites';
  String get removeFavorite => _isPt ? 'Remover dos favoritos' : 'Remove from favourites';
  String get addedToFavorites => _isPt ? 'Adicionada aos favoritos' : 'Added to favourites';
  String get removedFromFavorites => _isPt ? 'Removida dos favoritos' : 'Removed from favourites';
  String get cannotOpenLink => _isPt ? 'Não foi possível abrir a ligação.' : 'Could not open the link.';
  String get imageUnavailable => _isPt ? 'Imagem indisponível' : 'Image unavailable';
  String newsImage(String title) => _isPt ? 'Imagem da notícia: $title' : 'News image: $title';

  // Favoritos
  String get favoritesEmptyTitle => _isPt ? 'Ainda não tens favoritos' : 'No favourites yet';
  String get favoritesEmptyBody => _isPt
      ? 'Toca no coração de uma notícia para a guardar aqui. Os favoritos ficam disponíveis mesmo sem Internet.'
      : 'Tap the heart on a news item to save it here. Favourites are available even offline.';
  String get clearFavorites => _isPt ? 'Apagar todos os favoritos' : 'Delete all favourites';
  String get clearFavoritesQuestion => _isPt
      ? 'Tens a certeza? Esta ação não pode ser anulada.'
      : 'Are you sure? This action cannot be undone.';
  String get swipeToRemove => _isPt ? 'Desliza para remover' : 'Swipe to remove';

  // Definições
  String get appLanguage => _isPt ? 'Idioma da aplicação' : 'App language';
  String get systemLanguage => _isPt ? 'Idioma do dispositivo' : 'Device language';
  String get newsLanguageSubtitle => _isPt
      ? 'Usado na página inicial, categorias e pesquisa'
      : 'Used on the home page, categories and search';
  String get visibleCategories => _isPt ? 'Categorias visíveis' : 'Visible categories';
  String get categoriesHelp => _isPt
      ? 'Ativa/desativa e arrasta para reordenar.'
      : 'Toggle and drag to reorder.';
  String get atLeastOneCategory => _isPt ? 'Tem de existir pelo menos uma categoria visível.' : 'At least one category must be visible.';
  String get resetCategories => _isPt ? 'Repor categorias' : 'Reset categories';
  String get data => _isPt ? 'Dados' : 'Data';
  String get about => _isPt ? 'Sobre' : 'About';
  String get aboutBody => _isPt
      ? 'Trabalho prático de Arquiteturas Móveis 2026/27 — ISEC. Notícias fornecidas pela GNews API.'
      : 'Mobile Architectures practical work 2026/27 — ISEC. News provided by the GNews API.';
  String get dataSource => _isPt ? 'Fonte de dados' : 'Data source';
  String get demoMode => _isPt ? 'Modo demonstração (sem chave da API)' : 'Demo mode (no API key)';
  String get liveMode => 'GNews API v4';

  // Erros
  String errorTitle(NewsErrorType type) {
    switch (type) {
      case NewsErrorType.noInternet:
        return _isPt ? 'Sem ligação à Internet' : 'No Internet connection';
      case NewsErrorType.timeout:
        return _isPt ? 'O servidor demorou demasiado' : 'The server took too long';
      case NewsErrorType.unauthorized:
        return _isPt ? 'Chave da API inválida' : 'Invalid API key';
      case NewsErrorType.rateLimited:
        return _isPt ? 'Limite de pedidos atingido' : 'Request limit reached';
      case NewsErrorType.server:
        return _isPt ? 'Serviço de notícias indisponível' : 'News service unavailable';
      case NewsErrorType.invalidResponse:
        return _isPt ? 'Resposta inválida do servidor' : 'Invalid server response';
      case NewsErrorType.unknown:
        return _isPt ? 'Ocorreu um erro inesperado' : 'An unexpected error occurred';
    }
  }

  String errorBody(NewsErrorType type) {
    switch (type) {
      case NewsErrorType.noInternet:
        return _isPt
            ? 'Verifica a tua ligação e tenta novamente. Os favoritos continuam disponíveis.'
            : 'Check your connection and try again. Your favourites are still available.';
      case NewsErrorType.timeout:
        return _isPt ? 'Tenta novamente dentro de momentos.' : 'Please try again in a moment.';
      case NewsErrorType.unauthorized:
        return _isPt ? 'Confirma a GNEWS_API_KEY definida no env.json.' : 'Check the GNEWS_API_KEY set in env.json.';
      case NewsErrorType.rateLimited:
        return _isPt
            ? 'O plano gratuito da API tem um limite diário de pedidos. Tenta mais tarde.'
            : 'The free API plan has a daily request limit. Try again later.';
      case NewsErrorType.server:
      case NewsErrorType.invalidResponse:
      case NewsErrorType.unknown:
        return _isPt ? 'Tenta novamente mais tarde.' : 'Please try again later.';
    }
  }
}
