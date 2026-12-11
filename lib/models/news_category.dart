import 'package:flutter/material.dart';

import '../app_strings.dart';

/// Categorias suportadas pela GNews API (definidas localmente).
class NewsCategory {
  const NewsCategory(this.id, this.namePt, this.nameEn, this.icon);

  final String id;
  final String namePt;
  final String nameEn;
  final IconData icon;

  String label(AppStrings strings) => strings.isPt ? namePt : nameEn;

  static const List<NewsCategory> all = [
    NewsCategory('general', 'Geral', 'General', Icons.public),
    NewsCategory('world', 'Mundo', 'World', Icons.language),
    NewsCategory('nation', 'Nacional', 'Nation', Icons.flag),
    NewsCategory('business', 'Economia', 'Business', Icons.business_center),
    NewsCategory('technology', 'Tecnologia', 'Technology', Icons.computer),
    NewsCategory('entertainment', 'Entretenimento', 'Entertainment', Icons.movie),
    NewsCategory('sports', 'Desporto', 'Sports', Icons.sports_soccer),
    NewsCategory('science', 'Ciência', 'Science', Icons.science),
    NewsCategory('health', 'Saúde', 'Health', Icons.health_and_safety),
  ];
}
