import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/models/article.dart';

void main() {
  test('Article.fromGNews lê os campos e limpa o conteúdo', () {
    final article = Article.fromGNews({
      'id': 'abc',
      'title': 'Título',
      'description': 'Resumo',
      'content': 'Texto da notícia... [1234 chars]',
      'url': 'https://example.com/noticia',
      'image': 'https://example.com/img.jpg',
      'publishedAt': '2026-12-11T10:00:00Z',
      'source': {'name': 'Fonte', 'url': 'https://example.com'},
    });

    expect(article.id, 'abc');
    expect(article.source, 'Fonte');
    expect(article.content, 'Texto da notícia...');
  });

  test('Article sobrevive a toJson/fromJson (favoritos)', () {
    const article = Article(
      id: '1',
      title: 'T',
      description: 'D',
      content: 'C',
      image: '',
      source: 'S',
      author: '',
      publishedAt: '2026-12-11T10:00:00Z',
      url: 'https://example.com',
    );

    final copy = Article.fromJson(article.toJson());
    expect(copy.title, article.title);
    expect(copy.url, article.url);
  });
}
