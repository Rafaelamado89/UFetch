/// Tipos de erro tratados pela app (mensagens traduzidas em AppStrings).
enum NewsErrorType {
  noInternet,
  timeout,
  unauthorized,
  rateLimited,
  server,
  invalidResponse,
  unknown,
}

class NewsException implements Exception {
  const NewsException(this.type, [this.details]);

  final NewsErrorType type;
  final String? details;

  @override
  String toString() => 'NewsException($type${details != null ? ': $details' : ''})';
}
