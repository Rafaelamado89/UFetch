import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/article.dart';

void main() {
  test('Article.fromGNews remove o sufixo de conteúdo truncado', () {
    final a = Article.fromGNews({
      'id': 'abc',
      'title': 'Título',
      'description': 'Resumo',
      'content': 'Texto da notícia... [1234 chars]',
      'url': 'https://exemplo.pt/noticia',
      'image': 'https://exemplo.pt/img.jpg',
      'publishedAt': '2026-12-11T10:00:00Z',
      'source': {'name': 'Exemplo', 'url': 'https://exemplo.pt'},
    });
    expect(a.id, 'abc');
    expect(a.contentTruncated, isTrue);
    expect(a.content.contains('[1234 chars]'), isFalse);
    expect(a.sourceName, 'Exemplo');
  });

  test('Article serializa e desserializa (favoritos)', () {
    final a = Article.fromGNews({
      'title': 'T',
      'url': 'https://x.pt',
      'source': {'name': 'X'},
    });
    final b = Article.fromJson(a.toJson());
    expect(b.id, a.id);
    expect(b.title, 'T');
    expect(b.url, 'https://x.pt');
  });
}
