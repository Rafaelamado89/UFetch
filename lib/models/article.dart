class Article {
  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.image,
    required this.source,
    required this.author,
    required this.publishedAt,
    required this.url,
  });

  final String id;
  final String title;
  final String description;
  final String content;
  final String image;
  final String source;
  final String author;
  final String publishedAt;
  final String url;

  /// Converte um artigo da resposta da GNews API.
  factory Article.fromGNews(Map<String, dynamic> json) {
    final source = json['source'] as Map<String, dynamic>? ?? {};
    final url = '${json['url'] ?? ''}';

    // A GNews corta o conteúdo e acrescenta "... [1234 chars]".
    final content = '${json['content'] ?? ''}'
        .replaceAll(RegExp(r'\s*\[\+?\d+ chars\]\s*$'), '');

    return Article(
      id: '${json['id'] ?? url}',
      title: '${json['title'] ?? ''}',
      description: '${json['description'] ?? ''}',
      content: content,
      image: '${json['image'] ?? ''}',
      source: '${source['name'] ?? ''}',
      author: '${json['author'] ?? ''}',
      publishedAt: '${json['publishedAt'] ?? ''}',
      url: url,
    );
  }

  /// Para guardar nos favoritos (SharedPreferences).
  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: '${json['id'] ?? ''}',
        title: '${json['title'] ?? ''}',
        description: '${json['description'] ?? ''}',
        content: '${json['content'] ?? ''}',
        image: '${json['image'] ?? ''}',
        source: '${json['source'] ?? ''}',
        author: '${json['author'] ?? ''}',
        publishedAt: '${json['publishedAt'] ?? ''}',
        url: '${json['url'] ?? ''}',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'content': content,
        'image': image,
        'source': source,
        'author': author,
        'publishedAt': publishedAt,
        'url': url,
      };

  /// Data no formato dd/MM/yyyy HH:mm (hora local).
  String get formattedDate {
    final date = DateTime.tryParse(publishedAt)?.toLocal();
    if (date == null) return publishedAt;

    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}
