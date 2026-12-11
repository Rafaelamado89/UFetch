import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/article.dart';

/// Lançada quando a app é executada sem a chave da GNews.
class MissingApiKeyException implements Exception {
  const MissingApiKeyException();
}

class NewsService {
  // A chave NÃO está no código: é passada com
  // flutter run --dart-define-from-file=env.json
  static const _apiKey = String.fromEnvironment('GNEWS_API_KEY');
  static const _baseUrl = 'https://gnews.io/api/v4';
  static const _timeout = Duration(seconds: 15);
  static const _maxResults = 10;

  Future<List<Article>> _getArticles(
    String endpoint,
    Map<String, String> params,
  ) async {
    if (_apiKey.isEmpty) throw const MissingApiKeyException();

    final uri = Uri.parse('$_baseUrl/$endpoint').replace(queryParameters: {
      ...params,
      'max': '$_maxResults',
      'apikey': _apiKey,
    });

    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('GNews (${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final data = json['articles'] as List<dynamic>? ?? [];

    return data
        .map((item) => Article.fromGNews(item as Map<String, dynamic>))
        .where((article) => article.title.isNotEmpty)
        .toList(growable: false);
  }

  /// Notícias principais de uma categoria.
  Future<List<Article>> fetchTopHeadlines({
    String category = 'general',
    required String language,
  }) =>
      _getArticles('top-headlines', {
        'category': category,
        'lang': language,
      });

  /// Pesquisa por palavras-chave.
  Future<List<Article>> search(String query, {required String language}) =>
      _getArticles('search', {
        'q': query,
        'lang': language,
        'sortby': 'publishedAt',
      });
}
