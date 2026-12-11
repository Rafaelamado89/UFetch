import '../models/article.dart';
import 'news_service.dart';

/// Serviço de demonstração usado quando não é fornecida a GNEWS_API_KEY.
/// Permite ver e testar todos os ecrãs sem gastar pedidos da API.
class DemoNewsService implements NewsService {
  @override
  bool get isDemo => true;

  static const Duration _delay = Duration(milliseconds: 700);

  @override
  Future<List<Article>> topHeadlines({
    String category = 'general',
    String? lang,
    String? query,
  }) async {
    await Future<void>.delayed(_delay);
    var list = _articles(lang);
    if (category != 'general') {
      list = list.where((a) => a.$1 == category).toList();
    }
    return _filter(list.map((e) => e.$2), query);
  }

  @override
  Future<List<Article>> search({required String query, String? lang}) async {
    await Future<void>.delayed(_delay);
    return _filter(_articles(lang).map((e) => e.$2), query);
  }

  List<Article> _filter(Iterable<Article> list, String? query) {
    final q = query?.trim().toLowerCase() ?? '';
    final result = q.isEmpty
        ? list.toList()
        : list
            .where((a) =>
                a.title.toLowerCase().contains(q) ||
                a.description.toLowerCase().contains(q))
            .toList();
    result.sort((a, b) => (b.publishedAt ?? DateTime(0)).compareTo(a.publishedAt ?? DateTime(0)));
    return result;
  }

  List<(String, Article)> _articles(String? lang) {
    final pt = lang == 'pt';
    final now = DateTime.now();
    var i = 0;
    return [
      for (final s in _samples)
        (
          s.category,
          Article(
            id: 'demo-${s.category}-${i++}',
            title: pt ? s.titlePt : s.titleEn,
            description: pt ? s.descPt : s.descEn,
            content: (pt ? s.descPt : s.descEn) * 3,
            url: 'https://gnews.io/',
            imageUrl: 'https://picsum.photos/seed/ufetch$i/800/450',
            author: i.isEven ? 'Redação U-Fetch' : null,
            sourceName: s.source,
            sourceUrl: 'https://gnews.io/',
            publishedAt: now.subtract(Duration(minutes: 37 * i + 5)),
            lang: pt ? 'pt' : 'en',
            contentTruncated: i % 3 == 0,
          ),
        ),
    ];
  }

  static const _samples = <_Sample>[
    _Sample('general', 'Diário Demo',
        'Cimeira europeia termina com acordo sobre energia',
        'European summit ends with agreement on energy',
        'Os líderes europeus chegaram a um entendimento sobre o preço da energia para os próximos anos. ',
        'European leaders reached an understanding on energy prices for the coming years. '),
    _Sample('world', 'Mundo Hoje',
        'Missão espacial internacional chega a órbita lunar',
        'International space mission reaches lunar orbit',
        'A nave tripulada completou a manobra de inserção com sucesso, segundo a agência. ',
        'The crewed spacecraft successfully completed the insertion manoeuvre, the agency said. '),
    _Sample('nation', 'Jornal Nacional',
        'Nova linha ferroviária liga Coimbra a Aveiro em 30 minutos',
        'New railway line connects Coimbra and Aveiro in 30 minutes',
        'O novo serviço entra em funcionamento no próximo mês, com comboios a cada hora. ',
        'The new service starts next month, with trains every hour. '),
    _Sample('business', 'Economia Já',
        'Startups portuguesas captam investimento recorde',
        'Portuguese startups raise record investment',
        'O setor tecnológico nacional atraiu mais capital de risco do que em qualquer ano anterior. ',
        'The national tech sector attracted more venture capital than in any previous year. '),
    _Sample('technology', 'TecnoNews',
        'Novo chip móvel promete o dobro da autonomia',
        'New mobile chip promises twice the battery life',
        'O fabricante anunciou um processador com eficiência energética muito superior à geração anterior. ',
        'The manufacturer announced a processor with far better energy efficiency than the previous generation. '),
    _Sample('technology', 'TecnoNews',
        'Flutter lança versão com melhorias de desempenho',
        'Flutter releases version with performance improvements',
        'A nova versão do framework reduz o tempo de arranque das aplicações Android. ',
        'The new framework release reduces start-up time for Android apps. '),
    _Sample('entertainment', 'Cultura+',
        'Festival de cinema de Coimbra anuncia programação',
        'Coimbra film festival announces line-up',
        'A edição deste ano conta com mais de 80 filmes de 25 países. ',
        'This year\'s edition features more than 80 films from 25 countries. '),
    _Sample('sports', 'Desporto 24',
        'Académica vence e sobe ao segundo lugar',
        'Académica win and climb to second place',
        'Um golo nos descontos garantiu a vitória da equipa da casa. ',
        'A stoppage-time goal secured the win for the home side. '),
    _Sample('sports', 'Desporto 24',
        'Seleção prepara jogo decisivo de qualificação',
        'National team prepares for decisive qualifier',
        'O selecionador convocou três estreantes para o encontro da próxima semana. ',
        'The coach called up three newcomers for next week\'s match. '),
    _Sample('science', 'Ciência Viva',
        'Investigadores descobrem nova espécie no oceano Atlântico',
        'Researchers discover new species in the Atlantic Ocean',
        'A descoberta foi feita a mais de dois mil metros de profundidade. ',
        'The discovery was made more than two thousand metres deep. '),
    _Sample('health', 'Saúde Hoje',
        'Estudo associa caminhadas diárias a melhor sono',
        'Study links daily walks to better sleep',
        'Trinta minutos de caminhada por dia melhoram a qualidade do sono, conclui o estudo. ',
        'Thirty minutes of walking a day improves sleep quality, the study concludes. '),
    _Sample('business', 'Economia Já',
        'Inflação abranda pelo terceiro mês consecutivo',
        'Inflation slows for the third consecutive month',
        'Os preços dos bens alimentares registaram a maior descida desde o início do ano. ',
        'Food prices saw their largest drop since the beginning of the year. '),
  ];
}

class _Sample {
  const _Sample(this.category, this.source, this.titlePt, this.titleEn, this.descPt, this.descEn);

  final String category;
  final String source;
  final String titlePt;
  final String titleEn;
  final String descPt;
  final String descEn;
}
