/// Notícia obtida da API (ou guardada nos favoritos).
class Article {
  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.url,
    required this.sourceName,
    this.imageUrl,
    this.author,
    this.sourceUrl,
    this.publishedAt,
    this.lang,
    this.contentTruncated = false,
  });

  final String id;
  final String title;
  final String description;
  final String content;
  final String url;
  final String sourceName;
  final String? imageUrl;
  final String? author;
  final String? sourceUrl;
  final DateTime? publishedAt;
  final String? lang;

  /// true quando a API só devolve parte do conteúdo (ex.: "... [1234 chars]").
  final bool contentTruncated;

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
  bool get hasAuthor => author != null && author!.trim().isNotEmpty;
  bool get hasContent => content.trim().isNotEmpty;

  static final RegExp _truncatedSuffix = RegExp(r'\s*\.{0,3}\s*\[\d+\s*chars\]\s*$');

  /// Converte um artigo no formato da API GNews v4.
  factory Article.fromGNews(Map<String, dynamic> json) {
    final source = json['source'] is Map<String, dynamic>
        ? json['source'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final url = _str(json['url']);
    final rawContent = _str(json['content']);
    final truncated = _truncatedSuffix.hasMatch(rawContent);
    final content = rawContent.replaceAll(_truncatedSuffix, '').trim();

    final id = _str(json['id']);

    return Article(
      id: id.isNotEmpty ? id : url,
      title: _str(json['title']),
      description: _str(json['description']),
      content: truncated && content.isNotEmpty ? '$content…' : content,
      url: url,
      imageUrl: _nullableStr(json['image']),
      author: _nullableStr(json['author']),
      sourceName: _str(source['name']).isNotEmpty ? _str(source['name']) : '—',
      sourceUrl: _nullableStr(source['url']),
      publishedAt: DateTime.tryParse(_str(json['publishedAt']))?.toLocal(),
      lang: _nullableStr(json['lang']),
      contentTruncated: truncated || rawContent.isEmpty,
    );
  }

  /// Serialização para persistência local (favoritos).
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'content': content,
        'url': url,
        'imageUrl': imageUrl,
        'author': author,
        'sourceName': sourceName,
        'sourceUrl': sourceUrl,
        'publishedAt': publishedAt?.toIso8601String(),
        'lang': lang,
        'contentTruncated': contentTruncated,
      };

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: _str(json['id']),
        title: _str(json['title']),
        description: _str(json['description']),
        content: _str(json['content']),
        url: _str(json['url']),
        imageUrl: _nullableStr(json['imageUrl']),
        author: _nullableStr(json['author']),
        sourceName: _str(json['sourceName']),
        sourceUrl: _nullableStr(json['sourceUrl']),
        publishedAt: DateTime.tryParse(_str(json['publishedAt'])),
        lang: _nullableStr(json['lang']),
        contentTruncated: json['contentTruncated'] == true,
      );

  bool get isValid => title.isNotEmpty && url.isNotEmpty;

  static String _str(Object? value) => value == null ? '' : value.toString().trim();

  static String? _nullableStr(Object? value) {
    final s = _str(value);
    return s.isEmpty ? null : s;
  }

  @override
  bool operator ==(Object other) => other is Article && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
