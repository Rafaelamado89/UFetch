/// Configuração da API de notícias (GNews - https://gnews.io/).
///
/// A chave NÃO está no código fonte: é injetada em tempo de compilação com
///   flutter run --dart-define-from-file=env.json
/// onde `env.json` (ignorado pelo git) contém:
///   { "GNEWS_API_KEY": "a_tua_chave" }
///
/// Sem chave, a app arranca em "modo demonstração" com notícias de exemplo.
class ApiConfig {
  const ApiConfig._();

  static const String apiKey = String.fromEnvironment('GNEWS_API_KEY');
  static const String baseUrl = 'https://gnews.io/api/v4';

  /// O plano gratuito do GNews devolve no máximo 10 artigos por pedido.
  static const int pageSize = 10;
  static const Duration timeout = Duration(seconds: 15);

  static bool get hasKey => apiKey.isNotEmpty;
}
