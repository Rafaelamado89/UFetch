import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/article.dart';
import 'news_exception.dart';

/// Contrato do serviço de notícias (permite trocar a API real pelo modo demo).
abstract class NewsService {
  /// Idiomas de notícias suportados pelo filtro ('' = qualquer idioma).
  static const List<String> languages = ['', 'pt', 'en', 'es', 'fr', 'de', 'it'];

  bool get isDemo;

  /// Notícias em destaque / por categoria. [query] é opcional.
  Future<List<Article>> topHeadlines({
    String category = 'general',
    String? lang,
    String? query,
  });

  /// Pesquisa por palavras-chave.
  Future<List<Article>> search({required String query, String? lang});
}

/// Implementação com a API REST GNews v4 (https://gnews.io/docs/v4).
class GNewsService implements NewsService {
  GNewsService(this._apiKey, {http.Client? client}) : _client = client ?? http.Client();

  final String _apiKey;
  final http.Client _client;

  @override
  bool get isDemo => false;

  @override
  Future<List<Article>> topHeadlines({
    String category = 'general',
    String? lang,
    String? query,
  }) {
    return _fetch('top-headlines', {
      'category': category,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (lang != null && lang.isNotEmpty) 'lang': lang,
    });
  }

  @override
  Future<List<Article>> search({required String query, String? lang}) {
    // A GNews interpreta espaços como AND; aspas evitam erros de sintaxe com
    // caracteres especiais.
    final q = query.trim().replaceAll('"', '');
    return _fetch('search', {
      'q': q.contains(' ') ? '"$q"' : q,
      'sortby': 'publishedAt',
      if (lang != null && lang.isNotEmpty) 'lang': lang,
    });
  }

  Future<List<Article>> _fetch(String endpoint, Map<String, String> params) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/$endpoint').replace(
      queryParameters: {
        ...params,
        'max': '${ApiConfig.pageSize}',
        'apikey': _apiKey,
      },
    );

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConfig.timeout);
    } on SocketException {
      throw const NewsException(NewsErrorType.noInternet);
    } on TimeoutException {
      throw const NewsException(NewsErrorType.timeout);
    } on http.ClientException catch (e) {
      throw NewsException(NewsErrorType.noInternet, e.message);
    } on HandshakeException {
      throw const NewsException(NewsErrorType.noInternet);
    }

    switch (response.statusCode) {
      case 200:
        break;
      case 401:
        throw const NewsException(NewsErrorType.unauthorized);
      case 403:
      case 429:
        throw const NewsException(NewsErrorType.rateLimited);
      default:
        if (response.statusCode >= 500) {
          throw NewsException(NewsErrorType.server, '${response.statusCode}');
        }
        throw NewsException(NewsErrorType.invalidResponse, '${response.statusCode}');
    }

    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is! Map<String, dynamic> || body['articles'] is! List) {
        throw const NewsException(NewsErrorType.invalidResponse);
      }
      return (body['articles'] as List)
          .whereType<Map<String, dynamic>>()
          .map(Article.fromGNews)
          .where((a) => a.isValid)
          .toList(growable: false);
    } on FormatException {
      throw const NewsException(NewsErrorType.invalidResponse);
    }
  }
}
